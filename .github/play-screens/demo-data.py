"""Выдуманные данные для демо-компьютера (снимки Google Play).
python3 demo-data.py ru|kk|en <папка> — таблица sheet.xlsx и папка files/ с документами."""
import os
import sys

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill

lang, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)

T = {
    "ru": {
        "title": "Продажи по филиалам, декабрь 2026",
        "head": ["Филиал", "План, тыс. ₸", "Факт, тыс. ₸", "Выполнение", "Ответственный"],
        "rows": ["Алматы", "Астана", "Шымкент", "Караганда", "Актобе", "Павлодар"],
        "people": ["Сериков А.", "Иванова Е.", "Жумабеков Н.", "Ким О.", "Ахметова Д.", "Петров С."],
        "total": "Итого",
        "sheet": "Декабрь",
        "dirs": ["Документы", "Отчёты", "Договоры"],
        "docs": ["Продажи_декабрь.xlsx", "Акт_сверки_ТОО_Север.txt", "План_на_январь.txt"],
    },
    "kk": {
        "title": "Филиалдар бойынша сатылым, 2026 ж. желтоқсан",
        "head": ["Филиал", "Жоспар, мың ₸", "Нақты, мың ₸", "Орындалуы", "Жауапты"],
        "rows": ["Алматы", "Астана", "Шымкент", "Қарағанды", "Ақтөбе", "Павлодар"],
        "people": ["Сериков А.", "Иванова Е.", "Жұмабеков Н.", "Ким О.", "Ахметова Д.", "Петров С."],
        "total": "Барлығы",
        "sheet": "Желтоқсан",
        "dirs": ["Құжаттар", "Есептер", "Шарттар"],
        "docs": ["Сатылым_желтоқсан.xlsx", "Салыстыру_актісі.txt", "Қаңтар_жоспары.txt"],
    },
    "en": {
        "title": "Sales by branch, December 2026",
        "head": ["Branch", "Plan, k ₸", "Actual, k ₸", "Done", "Manager"],
        "rows": ["Almaty", "Astana", "Shymkent", "Karaganda", "Aktobe", "Pavlodar"],
        "people": ["A. Serikov", "E. Ivanova", "N. Zhumabekov", "O. Kim", "D. Akhmetova", "S. Petrov"],
        "total": "Total",
        "sheet": "December",
        "dirs": ["Documents", "Reports", "Contracts"],
        "docs": ["Sales_December.xlsx", "Reconciliation_North_LLP.txt", "Plan_January.txt"],
    },
}[lang]

PLAN = [48200, 39500, 27800, 21400, 15600, 12900]
FACT = [51340, 38120, 29910, 19870, 16480, 13250]

wb = Workbook()
ws = wb.active
ws.title = T["sheet"]
ws["A1"] = T["title"]
ws["A1"].font = Font(bold=True, size=16, color="4B2BE0")
brand = PatternFill("solid", fgColor="4B2BE0")
for c, h in enumerate(T["head"], 1):
    cell = ws.cell(row=3, column=c, value=h)
    cell.font = Font(bold=True, color="FFFFFF", size=12)
    cell.fill = brand
    cell.alignment = Alignment(horizontal="center")
for i, name in enumerate(T["rows"]):
    r = 4 + i
    ws.cell(row=r, column=1, value=name)
    ws.cell(row=r, column=2, value=PLAN[i]).number_format = "#,##0"
    ws.cell(row=r, column=3, value=FACT[i]).number_format = "#,##0"
    p = ws.cell(row=r, column=4, value=f"=C{r}/B{r}")
    p.number_format = "0.0%"
    ws.cell(row=r, column=5, value=T["people"][i])
    for c in (1, 2, 3, 5):
        ws.cell(row=r, column=c).font = Font(size=12)
    p.font = Font(size=12, bold=True, color="C62828" if FACT[i] < PLAN[i] else "2E7D32")
t = 4 + len(T["rows"])
ws.cell(row=t, column=1, value=T["total"]).font = Font(bold=True, size=12)
ws.cell(row=t, column=2, value=f"=SUM(B4:B{t-1})").number_format = "#,##0"
ws.cell(row=t, column=3, value=f"=SUM(C4:C{t-1})").number_format = "#,##0"
ws.cell(row=t, column=4, value=f"=C{t}/B{t}").number_format = "0.0%"
for c in range(2, 5):
    ws.cell(row=t, column=c).font = Font(bold=True, size=12)
for col, w in zip("ABCDE", (18, 16, 16, 14, 20)):
    ws.column_dimensions[col].width = w
wb.save(os.path.join(out, "sheet.xlsx"))

files = os.path.join(out, "files")
for d in T["dirs"]:
    os.makedirs(os.path.join(files, d), exist_ok=True)
wb.save(os.path.join(files, T["docs"][0]))
for name in T["docs"][1:]:
    with open(os.path.join(files, name), "w", encoding="utf-8") as f:
        f.write(T["title"] + "\n")
print("ok", lang, out)
