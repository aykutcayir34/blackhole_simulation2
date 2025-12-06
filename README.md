# Kerr Black Hole Simulation

A scientifically-inspired, interactive visualization of a rotating (Kerr) black hole, rendered in real-time using WebGL and three.js.

## Overview

This project simulates the visual appearance of a black hole by implementing **General Relativistic Raymarching** in a custom GLSL fragment shader. It traces paths of light (photons) as they travel through the curved spacetime near the black hole, visualizing phenomenon such as:

*   **Gravitational Lensing**: The bending of light from background stars and planets around the heavy mass.
*   **Einstein Ring**: The distortion of objects passing directly behind the black hole.
*   **Accretion Disk**: A glowing disk of matter orbiting the black hole, subject to Doppler beaming (one side appears brighter/blueshifted) and warping.
*   **Event Horizon (Shadow)**: The central dark region from which no light escapes.

## Features

*   **Real-time Raymarching**: Solves the geodesic equations (approximated) per pixel on the GPU.
*   **Orbiting Planets**: Two procedural planets orbit the black hole, demonstrating dynamic lensing effects as they pass behind the shadow.
*   **Dynamic Background**: A procedural starfield that gets distorted by the gravity well.
*   **Interactive Camera**: Move your mouse to orbit around the black hole.

## Controls

*   **Mouse Move**: Rotate camera view (Yaw and Pitch).
*   **Window Resize**: Automatically adjusts resolution.

## How to Run

This project uses vanilla JavaScript and `three.js` loaded via an Import Map (CDN), so it requires no build step to run locally.

### Using Python (simplest)
If you have Python installed:
```bash
python3 -m http.server
```
Then open `http://localhost:8000` in your browser.

### Using VS Code
Install the **Live Server** extension and click "Go Live".

### Using Node/Vite (optional)
If you prefer a full development environment:
1.  Run `npm install`
2.  Run `npm run dev`

## Technical Details

*   **Shader**: Investigating `fragment.glsl` reveals the core logic. It uses a step-based raymarcher that updates the ray's velocity vector based on the gravitational acceleration formula (simplified geodesic equation for performance) at each step.
*   **Performance**: The simulation is GPU-bound. Raymarching steps are capped at 300 to maintain framerate.

## License

MIT
