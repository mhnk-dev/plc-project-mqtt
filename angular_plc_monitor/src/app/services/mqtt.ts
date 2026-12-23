import { Injectable, signal } from '@angular/core';
import mqtt, { MqttClient } from 'mqtt';

@Injectable({
  providedIn: 'root',
})
export class Mqtt {
  private client!: MqttClient;

  readonly ioData = signal({
    sensor: false,
    camera: false,
    light: false
  });

  readonly statusData = signal({
    gateway: 'offline',
    plc: 'offline',
    time: ''
  });

  connect(): void {
    this.client = mqtt.connect('ws://localhost:9001', {
      clientId: 'angular_plc_' + Math.random().toString(16).slice(2),
      reconnectPeriod: 3000,
      connectTimeout: 10000
    });

    this.client.on('connect', () => {
      console.log('MQTT Connected');

      this.client.subscribe([
        'factory/line1/io',
        'factory/line1/status'
      ]);
    });

    this.client.on('message', (topic, message) => {
      try {
        const data = JSON.parse(message.toString());

        if (topic === 'factory/line1/io' && data.io) {
          this.ioData.set({
            sensor: !!data.io.sensor,
            camera: !!data.io.camera,
            light: !!data.io.light
          });
        }

        if (topic === 'factory/line1/status') {
          this.statusData.set({
            gateway: data.gateway ?? 'offline',
            plc: data.plc ?? 'offline',
            time: data.time ?? ''
          });
        }
      } catch (error) {
        console.error('Invalid MQTT JSON:', error);
      }
    });

    this.client.on('error', error => {
      console.error('MQTT Error:', error);
    });
  }

  writeTag(tag: string, value: boolean): void {
    if (!this.client?.connected) {
      console.error('MQTT is not connected');
      return;
    }

    const command = {
      command: 'write',
      tag: tag,
      value: value
    };

    this.client.publish(
      'factory/line1/cmd',
      JSON.stringify(command)
    );
  }

  disconnect(): void {
    this.client?.end();
  }
}
