import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  late MqttServerClient client;

  final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get stream => _controller.stream;

  Future<void> connect(String host) async {
    client = MqttServerClient(host, "flutter_plc_monitor");

    client.port = 1883;
    client.keepAlivePeriod = 20;
    client.logging(on: false);

    client.onConnected = () {
      debugPrint("MQTT Connected");

      client.subscribe("factory/line1/io", MqttQos.atLeastOnce);

      client.subscribe("factory/line1/status", MqttQos.atLeastOnce);
    };

    client.onDisconnected = () {
      debugPrint("MQTT Disconnected");
    };

    try {
      await client.connect();
    } catch (e) {
      debugPrint(e.toString());
      client.disconnect();
      return;
    }

    client.updates?.listen((messages) {
      final recMess = messages.first;

      final pubMess = recMess.payload as MqttPublishMessage;

      final payload = MqttPublishPayload.bytesToStringAsString(
        pubMess.payload.message,
      );

      try {
        final json = jsonDecode(payload);

        if (json is Map<String, dynamic>) {
          _controller.add(json);
        }
      } catch (e) {
        debugPrint("JSON Error : $e");
      }
    });
  }

  void writeSensor(bool value) {
    final builder = MqttClientPayloadBuilder();

    builder.addString(
      jsonEncode({"command": "write", "tag": "sensor", "value": value}),
    );

    client.publishMessage(
      "factory/line1/cmd",
      MqttQos.atLeastOnce,
      builder.payload!,
    );
  }

  void disconnect() {
    client.disconnect();
  }
}
