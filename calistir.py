"""Yaş Çay Alım ve Müstahsil Takip Sistemi için SQLite kurulum ve sorgu çalıştırıcısı."""

from pathlib import Path
import sqlite3

BASE_DIR = Path(__file__).resolve().parent
SQL_PATH = BASE_DIR / "cay_odev.sql"
DB_PATH = BASE_DIR / "cay_veritabani.db"


def split_sql_statements(sql_text: str) -> list[str]:
    """SQL metnini yorum satırlarını koruyarak tekil ifadelere böler."""
    statements: list[str] = []
    buffer: list[str] = []
    for line in sql_text.splitlines():
        buffer.append(line)
        if sqlite3.complete_statement("\n".join(buffer)):
            stmt = "\n".join(buffer).strip()
            if stmt:
                statements.append(stmt)
            buffer.clear()
    leftover = "\n".join(buffer).strip()
    if leftover:
        statements.append(leftover)
    return statements


def extract_title_and_sql(statement: str) -> tuple[str, str]:
    """Bir SQL ifadesinin başındaki -- SORGU ... yorumunu başlık olarak ayırır."""
    lines = statement.splitlines()
    title = ""
    sql_lines: list[str] = []
    in_header = True
    for line in lines:
        stripped = line.strip()
        if in_header and stripped.startswith("--"):
            text = stripped.lstrip("-").strip()
            if text.startswith("SORGU"):
                title = text
            continue
        if in_header and not stripped:
            continue
        in_header = False
        sql_lines.append(line)
    return title, "\n".join(sql_lines).strip()


def format_table(headers: list[str], rows: list[tuple]) -> str:
    """Sonuç satırlarını başlıklarıyla birlikte hizalı tablo olarak biçimlendirir."""
    str_rows = [["" if val is None else str(val) for val in row] for row in rows]
    widths = [len(header) for header in headers]
    for row in str_rows:
        for idx, cell in enumerate(row):
            widths[idx] = max(widths[idx], len(cell))

    sep = "+-" + "-+-".join("-" * w for w in widths) + "-+"
    header_line = "| " + " | ".join(h.ljust(widths[i]) for i, h in enumerate(headers)) + " |"
    data_lines = [
        "| " + " | ".join(cell.ljust(widths[i]) for i, cell in enumerate(row)) + " |"
        for row in str_rows
    ]
    return "\n".join([sep, header_line, sep, *data_lines, sep])


def main() -> None:
    if DB_PATH.exists():
        DB_PATH.unlink()

    sql_text = SQL_PATH.read_text(encoding="utf-8")
    statements = split_sql_statements(sql_text)

    with sqlite3.connect(DB_PATH) as conn:
        conn.execute("PRAGMA foreign_keys = ON;")
        cursor = conn.cursor()

        select_queries: list[tuple[str, str]] = []
        for stmt in statements:
            title, body = extract_title_and_sql(stmt)
            if not body:
                continue
            if body.lstrip().upper().startswith("SELECT"):
                select_queries.append((title or "SELECT Sorgusu", body))
            else:
                cursor.execute(body)

        conn.commit()
        print(f"Veritabanı oluşturuldu: {DB_PATH.name}\n")

        for title, query in select_queries:
            cursor.execute(query)
            headers = [desc[0] for desc in cursor.description]
            rows = cursor.fetchall()
            print(f"=== {title} ===")
            print(format_table(headers, rows))
            print(f"Toplam kayıt: {len(rows)}\n")


if __name__ == "__main__":
    main()
