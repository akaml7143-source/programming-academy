import json
import os
import queue
import threading
import uuid

import dart_bridge
from safe_executor import execute_user_source

BRIDGE_PORT = int(os.environ["ACADEMY_PYTHON_BRIDGE_PORT"])
commands = queue.Queue()
pending_inputs = {}
pending_lock = threading.Lock()
active_cancel = None
CANCEL_TOKEN = object()


def emit(event, **fields):
    message = {"event": event}
    message.update(fields)
    dart_bridge.send_bytes(BRIDGE_PORT, json.dumps(
        message, ensure_ascii=False
    ).encode("utf-8"))


def on_message(payload):
    global active_cancel
    try:
        message = json.loads(payload.decode("utf-8"))
    except Exception:
        return
    operation = message.get("op")
    if operation == "run":
        source = message.get("source", "")
        if isinstance(source, str) and len(source) <= 20000:
            commands.put(("run", str(message.get("run_id", "")), source))
    elif operation == "input":
        request_id = str(message.get("request_id", ""))
        with pending_lock:
            waiting = pending_inputs.get(request_id)
        value = message.get("value", "")
        if waiting is not None and isinstance(value, str):
            waiting.put(value[:2000])
    elif operation == "cancel":
        if active_cancel is not None:
            active_cancel.set()
        with pending_lock:
            waiting_items = list(pending_inputs.values())
        for waiting in waiting_items:
            waiting.put(CANCEL_TOKEN)


def execute_command(run_id, source):
    global active_cancel
    cancelled = threading.Event()
    active_cancel = cancelled
    emit("started", run_id=run_id)

    def send_output(text):
        emit("stdout", run_id=run_id, text=str(text)[:4000])

    def read_input(prompt):
        request_id = uuid.uuid4().hex
        waiting = queue.Queue()
        with pending_lock:
            pending_inputs[request_id] = waiting
        emit("input", run_id=run_id, request_id=request_id, prompt=str(prompt)[:500])
        try:
            while not cancelled.is_set():
                try:
                    value = waiting.get(timeout=0.25)
                    if value is CANCEL_TOKEN:
                        raise RuntimeError("أوقف المستخدم التنفيذ.")
                    return value
                except queue.Empty:
                    continue
            raise RuntimeError("أوقف المستخدم التنفيذ.")
        finally:
            with pending_lock:
                pending_inputs.pop(request_id, None)

    try:
        def send_ui(spec):
            emit("ui", run_id=run_id, ui=spec)

        result = execute_user_source(
            source, read_input, send_output, cancelled, send_ui
        )
        emit("done", run_id=run_id, success=True, message=result)
    except Exception as error:
        emit("done", run_id=run_id, success=False, message=str(error)[:1500])
    finally:
        active_cancel = None


def worker():
    while True:
        command = commands.get()
        if command[0] == "run":
            execute_command(command[1], command[2])


dart_bridge.set_enqueue_handler_func(BRIDGE_PORT, on_message)
emit("ready")
threading.Thread(target=worker, name="academy-python-runner", daemon=True).start()
threading.Event().wait()
