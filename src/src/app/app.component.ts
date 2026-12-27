import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet],
  templateUrl: './app.component.html',
  styleUrl: './app.component.scss'
})
export class AppComponent {
  title = 'Base Angular Container';

  readonly highlights = [
    {
      label: 'Angular 19',
      detail: 'Standalone components, SSR-ready project structure, and a production build pipeline.',
    },
    {
      label: 'Docker',
      detail: 'Develop with a live-reload container, then ship a small nginx production image.',
    },
    {
      label: 'Make',
      detail: 'One entry point for install, test, Docker, and GitHub Pages builds.',
    },
    {
      label: 'GitHub Pages',
      detail: 'Push to main and GitHub Actions publishes the static app automatically.',
    },
  ];

  readonly commands = [
    { command: 'make help', detail: 'List every available target' },
    { command: 'make start', detail: 'Run the Angular dev server' },
    { command: 'make docker-up', detail: 'Start the development container' },
    { command: 'make docker-prod-up', detail: 'Serve the production image' },
    { command: 'make pages-build', detail: 'Build the GitHub Pages bundle' },
  ];
}
