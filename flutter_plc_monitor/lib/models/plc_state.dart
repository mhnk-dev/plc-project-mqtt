class PlcState {
  bool sensor;
  bool camera;
  bool light;
  bool plcOnline;
  String time;
  PlcState({
    required this.sensor,
    required this.camera,
    required this.light,
    required this.plcOnline,
    required this.time,
  });
  factory PlcState.empty() {
    return PlcState(
      sensor: false,
      camera: false,
      light: false,
      plcOnline: false,
      time: "",
    );
  }
}
