import { Component, OnInit, OnDestroy } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { Mqtt } from './services/mqtt';

@Component({
  //imports: [RouterOutlet],
  selector: 'app-root',
  styleUrl: './app.css',
  templateUrl: './app.html',
})
export class App implements OnInit, OnDestroy {
  constructor(public mqtt: Mqtt) { }

  ngOnInit(): void {
    this.mqtt.connect();
  }

  ngOnDestroy(): void {
    this.mqtt.disconnect();
  }
}
