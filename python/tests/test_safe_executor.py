import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'app' / 'src'))
from safe_executor import execute_user_source, SafeExecutionError


class SafeExecutorTests(unittest.TestCase):
    def execute(self, source, inputs=()):
        supplied = iter(inputs)
        output = []
        result = execute_user_source(source, lambda prompt="": next(supplied), output.append)
        return result, "".join(output)

    def test_interactive_calculator(self):
        source = '''
a = float(input("الرقم الأول: "))
op = input("العملية (+, -, *, /): ")
b = float(input("الرقم الثاني: "))
ops = {
    "+": a + b,
    "-": a - b,
    "*": a * b,
    "/": a / b if b != 0 else "خطأ: القسمة على صفر",
}
print("النتيجة:", ops.get(op, "عملية غير صحيحة"))
'''
        _, output = self.execute(source, ["12", "*", "3"])
        self.assertIn("النتيجة: 36.0", output)

    def test_loops_functions_and_print(self):
        source = '''
def square(number):
    return number * number
total = 0
for value in range(1, 4):
    total += square(value)
print("المجموع:", total)
'''
        _, output = self.execute(source)
        self.assertIn("المجموع: 14", output)

    def test_import_is_rejected(self):
        with self.assertRaises(SafeExecutionError):
            self.execute("import os")

    def test_filesystem_access_is_not_available(self):
        with self.assertRaises(SafeExecutionError):
            self.execute('open("file.txt", "w")')

    def test_for_else_runs_only_without_break(self):
        _, output = self.execute('''
for value in range(5):
    if value == 2:
        break
else:
    print("else ran")
print("finished")
''')
        self.assertNotIn("else ran", output)
        self.assertIn("finished", output)

    def test_while_else_runs_only_without_break(self):
        _, output = self.execute('''
count = 0
while count < 3:
    count += 1
else:
    print("completed")
print("finished")
''')
        self.assertIn("completed", output)

    def test_power_operator_is_supported(self):
        _, output = self.execute('print("Power:", 2 ** 10)')
        self.assertIn("Power: 1024", output)

    def test_power_operator_is_bounded(self):
        with self.assertRaises(SafeExecutionError):
            self.execute("value = 2 ** 4096")

    def test_integer_multiplication_is_bounded(self):
        source = "value = 2\\nfor counter in range(2048):\\n    value *= 2\\nvalue *= value"
        with self.assertRaises(SafeExecutionError):
            self.execute(source)

    def test_python_ui_toolkit_emits_an_app_preview(self):
        previews = []
        source = '''
screen = ui_app(
    "Kivo",
    ui_column(
        ui_text("Welcome to Kivo", size=26, bold=True),
        ui_text("Sign in to continue"),
        ui_button("Create Account"),
        ui_input("Email address", "name@example.com"),
    ),
)
'''
        execute_user_source(source, lambda prompt="": "", lambda value: None,
                            ui_fn=previews.append)
        self.assertEqual(len(previews), 1)
        self.assertEqual(previews[0]["title"], "Kivo")
        self.assertEqual(previews[0]["body"]["type"], "column")
        self.assertEqual(previews[0]["body"]["children"][2]["type"], "button")
        self.assertEqual(previews[0]["body"]["children"][3]["label"], "Email address")

    def test_python_ui_toolkit_sanitizes_color_values(self):
        previews = []
        source = 'ui_app("Demo", ui_text("Hello", color="url(file://private)"))'
        execute_user_source(source, lambda prompt="": "", lambda value: None,
                            ui_fn=previews.append)
        self.assertEqual(previews[0]["body"]["color"], "#26352E")

    def test_unbounded_loop_stops(self):
        with self.assertRaises(SafeExecutionError):
            self.execute("while True: pass")


if __name__ == "__main__":
    unittest.main()
