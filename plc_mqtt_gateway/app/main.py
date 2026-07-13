import time
import json
import os

from database import Database
from plc import PLC
from mqtt_client import MQTT
from logger import logger

# State

STATE_FILE = "data/state.json"

# Database

db = Database()

for i in range(30):
    try:
        db.connect()
        break
    except Exception as e:
        print("Waiting for PostgreSQL...")
        time.sleep(2)
else:
    raise Exception("Database unavailable")

db.test()

# Load PLC Config

plc_config = db.get_plc()

if plc_config is None:
    logger.error("PLC config not found in database")
    exit()

PLC_IP = plc_config["ip"]
PLC_RACK = plc_config["rack"]
PLC_SLOT = plc_config["slot"]

logger.info(f"PLC Config Loaded {plc_config}")

# Load Tags

tags = db.get_tags()
logger.info(f"Tags Loaded: {tags}")

# MQTT Settings

MQTT_BROKER = os.getenv("MQTT_HOST", "localhost")
MQTT_TOPIC = "factory/line1/io"
STATUS_TOPIC = "factory/line1/status"
CMD_TOPIC = "factory/line1/cmd"

# Save State


def save_state(data):
    try:
        data["last_update"] = time.strftime("%Y-%m-%d %H:%M:%S")
        os.makedirs("data", exist_ok=True)
        with open(STATE_FILE, "w") as f:
            json.dump(data, f, indent=4)
    except Exception as e:
        logger.error(f"State Save Error: {e}")


# Publish Status


def publish_status(plc_status):
    status = {
        "gateway": "online",
        "plc": plc_status,
        "time": time.strftime("%Y-%m-%d %H:%M:%S"),
    }
    mqtt.publish(STATUS_TOPIC, json.dumps(status), retain=True)


# PLC Object

plc = PLC(PLC_IP, PLC_RACK, PLC_SLOT)

# MQTT Command Handler


def mqtt_command(client, userdata, msg):
    try:
        command = json.loads(msg.payload.decode())
        logger.info(f"MQTT COMMAND {command}")

        if command.get("command") != "write":
            return

        tag_name = command.get("tag")
        value = command.get("value")

        for tag in tags:

            if tag["name"] == tag_name:
                if not tag["writable"]:
                    logger.warning(f"Write rejected {tag_name}")
                    return

                plc.write_bool(tag["db"], tag["byte"], tag["bit"], value)
                verify = plc.read_bool(tag["db"], tag["byte"], tag["bit"])
                logger.info(f"PLC WRITE {tag_name}={value}")
                logger.info(f"PLC VERIFY {tag_name}={verify}")
                break

    except Exception as e:
        logger.error(f"Command Error: {e}")


# PLC Connect

if plc.connect():
    logger.info("PLC Connected")
else:
    logger.error("PLC Connection Failed")

# MQTT Connect

mqtt = MQTT(MQTT_BROKER, mqtt_command)
logger.info("Gateway Started")

# Main Loop

while True:
    try:
        plc_ok = plc.ensure_connection()
        io_data = {}

        for tag in tags:
            if tag["type"] == "bool":
                value = plc.read_bool(tag["db"], tag["byte"], tag["bit"])
                io_data[tag["name"]] = value

        payload = {"plc": "S7-1500", "io": io_data}
        save_state(payload)
        mqtt.publish(MQTT_TOPIC, json.dumps(payload), retain=True)
        publish_status("online" if plc_ok else "offline")
        logger.info(json.dumps(payload))
    except Exception as e:
        logger.error(f"MAIN LOOP ERROR: {e}")
        publish_status("offline")
    time.sleep(1)
