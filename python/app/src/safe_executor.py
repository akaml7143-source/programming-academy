import ast
import operator
import time


class SafeExecutionError(Exception):
    pass


class _Return(Exception):
    def __init__(self, value):
        self.value = value


class _Break(Exception):
    pass


class _Continue(Exception):
    pass


class _Function:
    def __init__(self, node, closure):
        self.node, self.closure = node, closure


_BIN = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul,
        ast.Div: operator.truediv, ast.FloorDiv: operator.floordiv, ast.Mod: operator.mod,
        ast.Pow: operator.pow}
_UNARY = {ast.UAdd: operator.pos, ast.USub: operator.neg, ast.Not: operator.not_}
_CMP = {ast.Eq: operator.eq, ast.NotEq: operator.ne, ast.Lt: operator.lt,
        ast.LtE: operator.le, ast.Gt: operator.gt, ast.GtE: operator.ge,
        ast.In: lambda a, b: a in b, ast.NotIn: lambda a, b: a not in b}


class _Runner:
    def __init__(self, input_fn, output_fn, cancelled=None, ui_fn=None):
        self.input_fn, self.output_fn, self.cancelled = input_fn, output_fn, cancelled
        self.ui_fn = ui_fn
        self.steps, self.depth, self.output_size = 0, 0, 0
        self.deadline = time.monotonic() + 4.0
        self.builtins = {
            "abs": abs, "all": all, "any": any, "bool": bool, "dict": dict,
            "enumerate": enumerate, "float": float, "int": int, "len": len,
            "list": list, "max": max, "min": min, "round": round, "set": set,
            "sorted": sorted, "str": str, "sum": sum, "tuple": tuple, "zip": zip,
            "range": self.safe_range, "print": self.safe_print, "input": self.safe_input,
            "ui_app": self.ui_app, "ui_text": self.ui_text,
            "ui_button": self.ui_button, "ui_input": self.ui_input,
            "ui_column": self.ui_column, "ui_row": self.ui_row,
            "ui_card": self.ui_card, "ui_spacer": self.ui_spacer,
        }

    def tick(self):
        self.steps += 1
        if self.steps > 15000:
            raise SafeExecutionError("تجاوز البرنامج الحد المسموح من خطوات التنفيذ.")
        if self.cancelled is not None and self.cancelled.is_set():
            raise SafeExecutionError("أوقف المستخدم تنفيذ البرنامج.")
        if time.monotonic() > self.deadline:
            raise SafeExecutionError("انتهى الوقت المسموح لتنفيذ البرنامج.")

    def safe_range(self, *args):
        value = range(*args)
        if len(value) > 10000:
            raise SafeExecutionError("حلقة range كبيرة جداً؛ الحد الأقصى 10000 عنصر.")
        return value

    def safe_print(self, *values, sep=" ", end="\n"):
        if len(values) > 100:
            raise SafeExecutionError("عدد عناصر print كبير جداً.")
        value = str(sep).join(str(v) for v in values) + str(end)
        remain = 50000 - self.output_size
        if remain <= 0:
            raise SafeExecutionError("وصل البرنامج إلى الحد الأقصى للمخرجات.")
        value = value[:remain]
        self.output_size += len(value)
        self.output_fn(value)

    def safe_input(self, prompt=""):
        started = time.monotonic()
        value = self.input_fn(str(prompt))
        self.deadline += time.monotonic() - started
        return value

    @staticmethod
    def _ui_text(value, limit=2000):
        return str(value)[:limit]

    @staticmethod
    def _ui_color(value, default):
        if not isinstance(value, str):
            return default
        raw = value.strip()
        if len(raw) not in (7, 9) or not raw.startswith("#"):
            return default
        if any(char not in "0123456789abcdefABCDEF" for char in raw[1:]):
            return default
        return raw

    def _ui_size(self, value, default, minimum=0, maximum=500):
        if isinstance(value, bool) or not isinstance(value, (int, float)):
            return default
        return max(minimum, min(maximum, value))

    def _ui_children(self, children):
        if len(children) > 40:
            raise SafeExecutionError("واجهة التطبيق تحتوي على عناصر أكثر من الحد المسموح.")
        for child in children:
            if not isinstance(child, dict):
                raise SafeExecutionError("كل عنصر داخل الواجهة يجب أن يكون ناتج دالة ui_*. ")
        return list(children)

    def ui_text(self, text, size=16, color="#26352E", bold=False, align="center"):
        return {
            "type": "text",
            "text": self._ui_text(text),
            "size": self._ui_size(size, 16, 9, 42),
            "color": self._ui_color(color, "#26352E"),
            "bold": bool(bold),
            "align": align if align in ("left", "right", "center", "start", "end") else "center",
        }

    def ui_button(self, text, variant="primary", color="#087F5B"):
        return {
            "type": "button",
            "text": self._ui_text(text, 120),
            "variant": variant if variant in ("primary", "outlined") else "primary",
            "color": self._ui_color(color, "#087F5B"),
        }

    def ui_input(self, label, placeholder=""):
        return {
            "type": "input",
            "label": self._ui_text(label, 120),
            "placeholder": self._ui_text(placeholder, 160),
        }

    def ui_column(self, *children, spacing=12):
        return {
            "type": "column",
            "spacing": self._ui_size(spacing, 12, 0, 48),
            "children": self._ui_children(children),
        }

    def ui_row(self, *children, spacing=8):
        return {
            "type": "row",
            "spacing": self._ui_size(spacing, 8, 0, 40),
            "children": self._ui_children(children),
        }

    def ui_card(self, *children, background="#FFFFFF", padding=14, radius=16):
        return {
            "type": "card",
            "background": self._ui_color(background, "#FFFFFF"),
            "padding": self._ui_size(padding, 14, 0, 40),
            "radius": self._ui_size(radius, 16, 0, 40),
            "children": self._ui_children(children),
        }

    def ui_spacer(self, height=16):
        return {"type": "spacer", "height": self._ui_size(height, 16, 0, 120)}

    def ui_app(self, title, body, background="#F5F7F6", direction="rtl"):
        if not isinstance(body, dict):
            raise SafeExecutionError("ui_app يحتاج عنصراً من دوال ui_column أو ui_card أو ui_row.")
        spec = {
            "title": self._ui_text(title, 120),
            "background": self._ui_color(background, "#F5F7F6"),
            "direction": direction if direction in ("rtl", "ltr") else "rtl",
            "body": body,
        }
        if self.ui_fn is not None:
            self.ui_fn(spec)
        return spec

    def check(self, value):
        if isinstance(value, str) and len(value) > 50000:
            raise SafeExecutionError("النص الناتج كبير جداً.")
        if isinstance(value, int) and value.bit_length() > 4096:
            raise SafeExecutionError("العدد الناتج كبير جداً.")
        if isinstance(value, (list, tuple, dict, set)) and len(value) > 10000:
            raise SafeExecutionError("مجموعة البيانات أكبر من الحد المسموح.")
        return value

    @staticmethod
    def check_name(name):
        if not name.isidentifier() or name.startswith("_"):
            raise SafeExecutionError("اسم المتغير غير مسموح.")

    def run(self, source):
        if not isinstance(source, str) or not source.strip():
            raise SafeExecutionError("اكتب كود Python أولاً.")
        if len(source) > 20000:
            raise SafeExecutionError("الكود أطول من الحد المسموح (20000 حرف).")
        try:
            tree = ast.parse(source, filename="<academy>", mode="exec")
        except SyntaxError as error:
            raise SafeExecutionError("خطأ صياغة في السطر %s: %s" %
                                     (error.lineno or 1, error.msg)) from None
        if sum(1 for _ in ast.walk(tree)) > 4000:
            raise SafeExecutionError("الكود يحتوي على تعليمات أكثر من الحد المسموح.")
        self.block(tree.body, {})
        return "اكتمل تنفيذ البرنامج."

    def block(self, body, env):
        for statement in body:
            self.tick()
            self.statement(statement, env)

    def assign(self, target, value, env):
        self.tick()
        if isinstance(target, ast.Name):
            self.check_name(target.id)
            env[target.id] = self.check(value)
        elif isinstance(target, (ast.Tuple, ast.List)):
            try:
                values = list(value)
            except TypeError:
                raise SafeExecutionError("لا يمكن توزيع هذه القيمة على المتغيرات.") from None
            if len(values) != len(target.elts):
                raise SafeExecutionError("عدد القيم لا يطابق عدد المتغيرات.")
            for child, item in zip(target.elts, values):
                self.assign(child, item, env)
        elif isinstance(target, ast.Subscript):
            container, index = self.expr(target.value, env), self.expr(target.slice, env)
            if not isinstance(container, (list, dict)):
                raise SafeExecutionError("التعديل متاح للقوائم والقواميس فقط.")
            container[index] = self.check(value)
        else:
            raise SafeExecutionError("نوع الإسناد هذا غير متاح في المختبر.")

    def statement(self, node, env):
        if isinstance(node, ast.Expr):
            self.expr(node.value, env)
        elif isinstance(node, ast.Assign):
            value = self.expr(node.value, env)
            for target in node.targets:
                self.assign(target, value, env)
        elif isinstance(node, ast.AnnAssign):
            if node.value is not None:
                self.assign(node.target, self.expr(node.value, env), env)
        elif isinstance(node, ast.AugAssign):
            if not isinstance(node.target, ast.Name):
                raise SafeExecutionError("الإسناد المختصر متاح للمتغيرات فقط.")
            self.check_name(node.target.id)
            operation = _BIN.get(type(node.op))
            if operation is None or node.target.id not in env:
                raise SafeExecutionError("العملية أو المتغير غير متاح.")
            env[node.target.id] = self.check(
                operation(env[node.target.id], self.expr(node.value, env)))
        elif isinstance(node, ast.If):
            self.block(node.body if self.expr(node.test, env) else node.orelse, env)
        elif isinstance(node, ast.For):
            values = self.expr(node.iter, env)
            if not isinstance(values, (list, tuple, str, range, dict, set)) or len(values) > 10000:
                raise SafeExecutionError("حلقة for تقبل مجموعة صغيرة أو range حتى 10000 عنصر.")
            broke = False
            try:
                for value in values:
                    self.tick()
                    self.assign(node.target, value, env)
                    try:
                        self.block(node.body, env)
                    except _Continue:
                        continue
            except _Break:
                broke = True
            if not broke:
                self.block(node.orelse, env)
        elif isinstance(node, ast.While):
            count = 0
            broke = False
            try:
                while self.expr(node.test, env):
                    self.tick()
                    count += 1
                    if count > 10000:
                        raise SafeExecutionError("تجاوزت حلقة while الحد الأقصى للتكرار.")
                    try:
                        self.block(node.body, env)
                    except _Continue:
                        continue
            except _Break:
                broke = True
            if not broke:
                self.block(node.orelse, env)
        elif isinstance(node, ast.FunctionDef):
            self.check_name(node.name)
            args = node.args
            if args.vararg or args.kwarg or args.kwonlyargs or args.posonlyargs:
                raise SafeExecutionError("هذا النوع من معاملات الدوال غير مدعوم حالياً.")
            for arg in args.args:
                self.check_name(arg.arg)
            env[node.name] = _Function(node, env)
        elif isinstance(node, ast.Return):
            raise _Return(self.expr(node.value, env) if node.value else None)
        elif isinstance(node, ast.Break):
            raise _Break()
        elif isinstance(node, ast.Continue):
            raise _Continue()
        elif isinstance(node, ast.Pass):
            return
        else:
            raise SafeExecutionError("هذه التعليمة غير متاحة: " + type(node).__name__)

    def call_function(self, function, args, kwargs):
        node = function.node
        if kwargs:
            raise SafeExecutionError("استخدم معاملات الدالة بالترتيب.")
        params, defaults = node.args.args, node.args.defaults
        required = len(params) - len(defaults)
        if len(args) < required or len(args) > len(params) or self.depth >= 30:
            raise SafeExecutionError("عدد المعاملات أو عمق استدعاء الدالة تجاوز الحد.")
        local = dict(function.closure)
        default_values = [self.expr(item, function.closure) for item in defaults]
        for i, param in enumerate(params):
            local[param.arg] = args[i] if i < len(args) else default_values[i-required]
        self.depth += 1
        try:
            try:
                self.block(node.body, local)
            except _Return as returned:
                return self.check(returned.value)
            return None
        finally:
            self.depth -= 1

    def call(self, node, env):
        if len(node.args) > 100 or any(isinstance(x, ast.Starred) for x in node.args):
            raise SafeExecutionError("المعاملات الموسعة غير متاحة.")
        args = [self.expr(x, env) for x in node.args]
        kwargs = {}
        for keyword in node.keywords:
            if keyword.arg is None or keyword.arg.startswith("_"):
                raise SafeExecutionError("المعاملات الموسعة غير متاحة.")
            kwargs[keyword.arg] = self.expr(keyword.value, env)
        if isinstance(node.func, ast.Name):
            name = node.func.id
            self.check_name(name)
            if name in self.builtins:
                if name == "input" and (kwargs or len(args) > 1):
                    raise SafeExecutionError("input يقبل رسالة واحدة فقط.")
                return self.check(self.builtins[name](*args, **kwargs))
            target = env.get(name)
            if isinstance(target, _Function):
                return self.call_function(target, args, kwargs)
            raise SafeExecutionError("الدالة غير معروفة أو غير مسموحة: " + name)
        if isinstance(node.func, ast.Attribute):
            if node.func.attr != "get":
                raise SafeExecutionError("هذه الدالة أو الخاصية غير متاحة.")
            base = self.expr(node.func.value, env)
            if not isinstance(base, dict) or kwargs or len(args) not in (1, 2):
                raise SafeExecutionError("get متاحة للقواميس فقط، وتقبل مفتاحاً وقيمة افتراضية.")
            return self.check(base.get(args[0], args[1] if len(args) == 2 else None))
        raise SafeExecutionError("لا يمكن تشغيل هذا النوع من الاستدعاءات.")

    def expr(self, node, env):
        self.tick()
        if isinstance(node, ast.Constant):
            return self.check(node.value)
        if isinstance(node, ast.Name):
            self.check_name(node.id)
            if node.id in env:
                return env[node.id]
            if node.id in ("True", "False", "None"):
                return {"True": True, "False": False, "None": None}[node.id]
            if node.id in self.builtins:
                return self.builtins[node.id]
            raise SafeExecutionError("المتغير غير معرّف: " + node.id)
        if isinstance(node, ast.List):
            return self.check([self.expr(x, env) for x in node.elts])
        if isinstance(node, ast.Tuple):
            return self.check(tuple(self.expr(x, env) for x in node.elts))
        if isinstance(node, ast.Set):
            return self.check(set(self.expr(x, env) for x in node.elts))
        if isinstance(node, ast.Dict):
            return self.check({self.expr(k, env): self.expr(v, env)
                               for k, v in zip(node.keys, node.values)})
        if isinstance(node, ast.BinOp):
            operation = _BIN.get(type(node.op))
            if operation is None:
                raise SafeExecutionError("هذه العملية غير متاحة؛ الأسس غير مدعومة.")
            left, right = self.expr(node.left, env), self.expr(node.right, env)
            if isinstance(node.op, ast.Pow):
                if not isinstance(right, (int, float)) or abs(right) > 10000:
                    raise SafeExecutionError("الأس كبير جداً في المختبر التعليمي.")
                if (isinstance(left, int) and isinstance(right, int) and right > 0
                        and abs(left) > 1 and left.bit_length() * right > 4096):
                    raise SafeExecutionError("العدد الناتج عن الأس كبير جداً.")
            if isinstance(node.op, ast.Mult):
                if isinstance(left, int) and isinstance(right, int):
                    if left and right and left.bit_length() + right.bit_length() > 4097:
                        raise SafeExecutionError("العدد الناتج كبير جداً.")
                if isinstance(left, (str, list, tuple)) and isinstance(right, int) and len(left)*max(right, 0)>50000:
                    raise SafeExecutionError("حجم النص أو القائمة بعد الضرب كبير جداً.")
                if isinstance(right, (str, list, tuple)) and isinstance(left, int) and len(right)*max(left, 0)>50000:
                    raise SafeExecutionError("حجم النص أو القائمة بعد الضرب كبير جداً.")
            return self.check(operation(left, right))
        if isinstance(node, ast.UnaryOp):
            operation = _UNARY.get(type(node.op))
            if operation is None:
                raise SafeExecutionError("هذه العملية غير متاحة.")
            return self.check(operation(self.expr(node.operand, env)))
        if isinstance(node, ast.BoolOp):
            result = True if isinstance(node.op, ast.And) else False
            for child in node.values:
                result = self.expr(child, env)
                if isinstance(node.op, ast.And) and not result:
                    return result
                if isinstance(node.op, ast.Or) and result:
                    return result
            return result
        if isinstance(node, ast.Compare):
            left = self.expr(node.left, env)
            for op_node, comparator in zip(node.ops, node.comparators):
                operation = _CMP.get(type(op_node))
                if operation is None:
                    raise SafeExecutionError("نوع المقارنة هذا غير متاح.")
                right = self.expr(comparator, env)
                if not operation(left, right):
                    return False
                left = right
            return True
        if isinstance(node, ast.IfExp):
            return self.expr(node.body if self.expr(node.test, env) else node.orelse, env)
        if isinstance(node, ast.Subscript):
            base, index = self.expr(node.value, env), self.expr(node.slice, env)
            if not isinstance(base, (list, tuple, str, dict)):
                raise SafeExecutionError("الفهرسة متاحة للقوائم والنصوص والقواميس فقط.")
            return self.check(base[index])
        if isinstance(node, ast.Slice):
            return slice(self.expr(node.lower, env) if node.lower else None,
                         self.expr(node.upper, env) if node.upper else None,
                         self.expr(node.step, env) if node.step else None)
        if isinstance(node, ast.Call):
            return self.call(node, env)
        if isinstance(node, ast.JoinedStr):
            parts = []
            for item in node.values:
                if isinstance(item, ast.Constant):
                    parts.append(str(item.value))
                elif isinstance(item, ast.FormattedValue):
                    value = self.expr(item.value, env)
                    parts.append(repr(value) if item.conversion == 114 else str(value))
                else:
                    raise SafeExecutionError("تنسيق النص غير مدعوم.")
            return self.check("".join(parts))
        raise SafeExecutionError("هذا التعبير غير متاح: " + type(node).__name__)


def execute_user_source(source, input_fn, output_fn, cancelled=None, ui_fn=None):
    return _Runner(input_fn, output_fn, cancelled, ui_fn).run(source)
