import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'mqtt/mqtt_service.dart';
import 'providers/plc_provider.dart';

void main() {
  final mqtt = MqttService();
  runApp(
    ChangeNotifierProvider(
      create: (_) {
        final provider = PlcProvider(mqtt);

        mqtt.connect('localhost');

        provider.start();

        return provider;
      },

      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PLC Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(title: ''),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    final plc = context.watch<PlcProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              plc.state.plcOnline ? "PLC ONLINE" : "PLC OFFLINE",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: plc.state.plcOnline ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 25),
            Card(
              child: SwitchListTile(
                title: const Text("Sensor"),
                subtitle: const Text("Read / Write"),
                value: plc.state.sensor,
                onChanged: (value) {
                  plc.changeSensor(value);
                },
              ),
            ),
            const SizedBox(height: 15),
            Card(
              child: ListTile(
                title: const Text("Camera"),
                subtitle: const Text("Read Only"),
                trailing: Icon(
                  plc.state.camera ? Icons.check_circle : Icons.cancel,
                  color: plc.state.camera ? Colors.green : Colors.red,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Card(
              child: ListTile(
                title: const Text("Light"),
                subtitle: const Text("Read Only"),
                trailing: Icon(
                  plc.state.light ? Icons.check_circle : Icons.cancel,
                  color: plc.state.light ? Colors.green : Colors.red,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Text("Last Update: ${plc.state.time}"),
            const SizedBox(height: 10),
            Text(plc.connected ? "MQTT Connected" : "MQTT Disconnected"),
          ],
        ),
      ),
    );
  }
}
