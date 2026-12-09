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

    def test_unbounded_loop_stops(self):
        with self.assertRaises(SafeExecutionError):
            self.execute("while True: pass")


if __name__ == "__main__":
    unittest.main()
