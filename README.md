# Base Angular Container

![Angular](https://img.shields.io/badge/Angular-%23DD0031.svg?style=for-the-badge&logo=angular&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-%23007ACC.svg?style=for-the-badge&logo=typescript&logoColor=white)
![GitHub Pages](https://img.shields.io/badge/GitHub%20Pages-222222?style=for-the-badge&logo=githubpages&logoColor=white)
![License](https://img.shields.io/github/license/robanstha/base-angular-container?style=for-the-badge)

A production-ready Angular starter with a Make-driven workflow, Docker development and production images, CI, and GitHub Pages deployment.

## Features

- Angular 19 application with standalone components
- Makefile with a self-documenting `make help` menu
- Development container with live reload
- Multi-stage production image served by nginx
- GitHub Actions CI for type-check, tests, and production builds
- GitHub Actions workflow that deploys the static app to GitHub Pages

## Prerequisites

- Node.js 22 (see `.nvmrc`)
- npm
- GNU Make
- Docker and Docker Compose, if you want the container workflow

## Quick start

```bash
git clone https://github.com/robanstha/base-angular-container.git
cd base-angular-container
make install
make start
```

Open [http://localhost:4200](http://localhost:4200).

Run `make` or `make help` to see every target.

## Make targets

| Target | Description |
| --- | --- |
| `make help` | Show the colored help menu |
| `make install` | Install Angular dependencies |
| `make start` | Start the Angular development server |
| `make build` | Create a production build |
| `make test` | Run unit tests |
| `make check` | Type-check, test, and build |
| `make docker-up` | Start the development container |
| `make docker-prod-up` | Build and run the production nginx image |
| `make pages-build` | Build a static bundle for GitHub Pages |

## Docker

Development, with the source mounted for live reload:

```bash
make docker-up
```

The app is available at [http://localhost:4200](http://localhost:4200).

Production image, served by nginx:

```bash
make docker-prod-up
```

The production container is available at [http://localhost:8080](http://localhost:8080).

You can also use Compose directly:

```bash
docker compose up --build
docker compose -f docker-compose.prod.yml up --build
```

## GitHub Pages

Yes. This repository can deploy to GitHub Pages with GitHub Actions.

The workflow in [`.github/workflows/pages.yml`](.github/workflows/pages.yml):

1. Builds the Angular app with the Pages base href
2. Copies `index.html` to `404.html` so client-side routes work
3. Publishes `src/dist/angular-frontend/browser`

After the first push to `main`:

1. Open **Settings → Pages**
2. Set **Source** to **GitHub Actions** if it is not already selected
3. Wait for the **Deploy to GitHub Pages** workflow to finish

The site is then available at:

```text
https://robanstha.github.io/base-angular-container/
```

To preview the Pages build locally:

```bash
make pages-build
npx --yes serve src/dist/angular-frontend/browser
```

## Project structure

```text
base-angular-container/
├── .github/workflows/     # CI and GitHub Pages deployment
├── docker/nginx.conf      # Production nginx config
├── src/                   # Angular application
├── Dockerfile             # Production multi-stage image
├── Dockerfile.dev         # Development image
├── docker-compose.yml     # Development Compose stack
├── docker-compose.prod.yml
├── Makefile               # Local workflow entry point
└── README.md
```

## Customization

- Replace the starter UI in `src/src/app/`
- Adjust Angular CLI settings in `src/angular.json`
- Change nginx behavior in `docker/nginx.conf`
- Keep the Pages `base-href` in sync with the repository name if you rename the project

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Commit your changes: `git commit -m 'Add feature or fix'`
4. Push the branch: `git push origin feature-name`
5. Open a pull request

## Contact

- GitHub: [@robanstha](https://github.com/robanstha)
