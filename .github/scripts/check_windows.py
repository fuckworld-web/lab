import sys
import time
from pathlib import Path
from queue import Empty, Queue
from threading import Thread

import pyte
from PIL import Image, ImageDraw, ImageFont
from winpty import PtyProcess

sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parents[2]
SCREENSHOTS = ROOT / "screenshots"
SCREENSHOTS.mkdir(exist_ok=True)
FONT = ImageFont.truetype(r"C:\Windows\Fonts\consola.ttf", 19)


class Console:
    def __init__(self, batch):
        self.batch = batch
        self.screen = pyte.Screen(116, 150)
        self.stream = pyte.Stream(self.screen)
        self.process = PtyProcess.spawn(
            ["cmd.exe", "/d", "/q", "/c", batch],
            cwd=str(ROOT),
            dimensions=(150, 116),
        )
        self.tail = ""
        self.start_line = 0
        self.output = Queue()
        Thread(target=self.read_output, daemon=True).start()

    def read_output(self):
        try:
            while True:
                data = self.process.read(4096)
                if data:
                    self.output.put(data)
        except (EOFError, OSError):
            self.output.put(None)

    def wait(self, needle):
        deadline = time.monotonic() + 16
        while needle not in self.tail:
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                break
            try:
                output = self.output.get(timeout=remaining)
            except Empty:
                break
            if output is None:
                break
            self.stream.feed(output)
            self.tail = "\n".join(self.screen.display[self.start_line:])
        if needle not in self.tail:
            print("\n".join(self.screen.display).rstrip())
            raise AssertionError(f"{self.batch} did not show {needle!r}")

    def answer(self, prompt, answer):
        self.wait(prompt)
        self.start_line = self.screen.cursor.y
        self.tail = ""
        self.process.write(answer)

    def capture(self, name, start, end=None):
        lines = [line.rstrip() for line in self.screen.display]
        start_index = max(i for i, line in enumerate(lines) if start in line)
        if end:
            end_index = next(
                i for i in range(start_index, len(lines)) if end in lines[i]
            ) + 1
        else:
            end_index = len(lines)
        lines = lines[start_index:end_index]
        while lines and not lines[-1]:
            lines.pop()
        width = max(740, int(max(FONT.getlength(line) for line in lines)) + 42)
        image = Image.new("RGB", (width, 52 + 25 * len(lines)), "#0d1117")
        draw = ImageDraw.Draw(image)
        draw.rectangle((0, 0, width, 34), fill="#242a32")
        draw.text((18, 8), self.batch + " · Windows (GitHub Actions)",
                  font=FONT, fill="#ffffff")
        for i, line in enumerate(lines):
            draw.text((18, 42 + i * 25), line, font=FONT, fill="#e6edf3")
        image.save(SCREENSHOTS / (name + ".png"))

    def close(self):
        if self.process.isalive():
            self.process.close()


def chapter1(console):
    for prompt, answer in [
        ("нужны новые команды и интеграции", "2"),
        ("удобнее платить за сервис", "1"),
        ("тестирование и настройку", "2"),
        ("администрировать сервер некому", "1"),
        ("допустим облачный сервис", "1"),
    ]:
        console.answer(prompt, answer)
    console.wait("Рекомендация: Mattermost")


def chapter2(console):
    for i, answer in enumerate("12345", 1):
        console.wait(f"Фрагмент {i} из 5")
        console.answer("Тип дефекта:", answer)
    console.wait("Уровень ревьюера: Senior")
    assert "Очки: 10" in console.tail
    assert "Точность: 100%" in console.tail


def chapter3(console):
    for prompt, answer in [
        ("Контроль данных:", "50\r"),
        ("Удобство команды:", "30\r"),
        ("Обслуживание:", "20\r"),
    ]:
        console.wait(prompt)
        console.answer("> ", answer)
    for service, ratings in [
        ("Slack", "255"),
        ("Mattermost", "543"),
        ("Rocket.Chat", "533"),
    ]:
        console.wait(service)
        for prompt, answer in zip(
            ("Контроль данных:", "Удобство команды:", "Обслуживание:"),
            ratings,
        ):
            console.answer(prompt, answer)
    console.wait("Победитель: Mattermost")
    assert "350 | 430 | 400" in console.tail


def standalone(batch, test, title, end):
    console = Console(batch)
    try:
        test(console)
        console.capture(Path(batch).stem, title, end)
    finally:
        console.close()


standalone("chapter1.bat", chapter1, "=== Выбор корпоративного",
           "Рекомендация: Mattermost")
standalone("chapter2.bat", chapter2, "Фрагмент 5 из 5",
           "Уровень ревьюера: Senior")
standalone("chapter3.bat", chapter3, "=== Матрица решений",
           "Победитель: Mattermost")

console = Console("lab_system.bat")
try:
    console.wait("Выбери пункт:")
    console.capture("menu", "=== Лабораторная", "Выбери пункт:")
    console.answer("Выбери пункт:", "4")
    chapter1(console)
    chapter2(console)
    chapter3(console)
    console.wait("Отчёт сохранён в report.txt.")
    console.capture("combined", "=== Итоговый отчёт системы",
                    "Отчёт сохранён в report.txt.")
    results = (ROOT / "report.txt").read_text(encoding="utf-8")
    assert "Рекомендация: Mattermost" in results
    assert "Уровень ревьюера: Senior" in results
    assert "Победитель сравнительного анализа: Mattermost" in results
finally:
    console.close()

print("Проверены отдельный запуск трёх модулей, меню, пункт 4 и report.txt.")
