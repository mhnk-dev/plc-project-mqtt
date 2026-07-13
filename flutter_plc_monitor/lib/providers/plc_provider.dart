import 'package:flutter/material.dart';
import '../mqtt/mqtt_service.dart';
import '../models/plc_state.dart';

class PlcProvider extends ChangeNotifier {
  final MqttService mqtt;

  PlcState state = PlcState.empty();

  bool connected = false;

  PlcProvider(this.mqtt);

  Future<void> start() async {
    mqtt.stream.listen((data) {
      if (data.containsKey("io")) {
        final io = data["io"];

        state.sensor = io["sensor"] ?? false;

        state.camera = io["camera"] ?? false;

        state.light = io["light"] ?? false;
      }

      if (data.containsKey("plc")) {
        state.plcOnline = data["plc"] == "online";
      }

      if (data.containsKey("time")) {
        state.time = data["time"];
      }

      connected = true;

      notifyListeners();
    });
  }

  void changeSensor(bool value) {
    state.sensor = value;

    notifyListeners();

    mqtt.writeSensor(value);
  }
}
