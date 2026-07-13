import paho.mqtt.client as mqtt
import time


class MQTT:

    def __init__(self, broker, on_message):
        self.broker = broker
        self.client = mqtt.Client()
        self.client.on_message = on_message
        self.client.on_disconnect = self.on_disconnect
        self.client.connect(broker, 1883, 60)
        self.client.subscribe("factory/line1/cmd")
        self.client.loop_start()
        print("MQTT Connected", flush=True)

    def on_disconnect(self, client, userdata, rc):
        if rc != 0:
            print("MQTT Disconnected - reconnecting", flush=True)

    def publish(self, topic, message, retain=False):
        try:
            self.client.publish(topic, message, retain=retain)
        except Exception as e:
            print("MQTT Publish Error:", e, flush=True)
