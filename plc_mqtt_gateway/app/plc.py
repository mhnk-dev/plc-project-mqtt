import snap7
import time


class PLC:

    def __init__(self, ip, rack, slot):
        self.ip = ip
        self.rack = rack
        self.slot = slot
        self.client = snap7.client.Client()

    def connect(self):
        try:
            if self.client.get_connected():
                return True
            print("Connecting PLC...", flush=True)
            self.client.connect(self.ip, self.rack, self.slot)
            if self.client.get_connected():
                print("PLC Connected", flush=True)
                return True
        except Exception as e:
            print("PLC Connect Error:", e, flush=True)
        return False

    def ensure_connection(self):
        if not self.client.get_connected():
            return self.connect()
        return True

    def read_bool(self, db, byte, bit):
        try:
            self.ensure_connection()
            data = self.client.db_read(db, byte, 1)
            return bool((data[0] >> bit) & 1)
        except Exception as e:
            print("PLC Read Error:", e, flush=True)
            self.client.disconnect()
            return False

    def write_bool(self, db, byte, bit, value):
        try:
            self.ensure_connection()
            data = self.client.db_read(db, byte, 1)
            if value:
                data[0] |= 1 << bit
            else:
                data[0] &= ~(1 << bit)
            self.client.db_write(db, byte, data)
        except Exception as e:
            print("PLC Write Error:", e, flush=True)
            self.client.disconnect()
