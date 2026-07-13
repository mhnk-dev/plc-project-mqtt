import os
import psycopg


class Database:

    def __init__(self):
        self.host = os.getenv("POSTGRES_HOST", "localhost")
        self.db = os.getenv("POSTGRES_DB", "plc_gateway")
        self.user = os.getenv("POSTGRES_USER", "plcuser")
        self.password = os.getenv("POSTGRES_PASSWORD", "plcpassword")
        self.connection = None

    def connect(self):
        self.connection = psycopg.connect(
            host=self.host, dbname=self.db, user=self.user, password=self.password
        )
        print("PostgreSQL Connected")

    def close(self):
        if self.connection:
            self.connection.close()

    def test(self):
        cursor = self.connection.cursor()
        cursor.execute("SELECT version();")
        result = cursor.fetchone()
        print(result[0])
        cursor.close()

    def get_plc(self):
        cursor = self.connection.cursor()

        cursor.execute("""
            SELECT
                name,
                ip,
                rack,
                slot
            FROM plcs
            LIMIT 1;
            """)

        plc = cursor.fetchone()
        cursor.close()

        if plc:
            return {"name": plc[0], "ip": plc[1], "rack": plc[2], "slot": plc[3]}
        return None

    def get_tags(self):
        cursor = self.connection.cursor()

        cursor.execute("""
            SELECT
                id,
               name,
               db_number,
               byte_number,
               bit_number,
                data_type,
                writable
            FROM tags
            ORDER BY id;
            """)

        rows = cursor.fetchall()
        cursor.close()
        tags = []

        for row in rows:
            tags.append(
                {
                    "id": row[0],
                    "name": row[1],
                    "db": row[2],
                    "byte": row[3],
                    "bit": row[4],
                    "type": row[5],
                    "writable": row[6],
                }
            )

        return tags
