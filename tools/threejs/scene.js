// One scene, two hosts: live.html (interactive) and index.html (video render).
// render(t) must depend only on t, so every video frame is repeatable.
import * as THREE from "three";
import { RoomEnvironment } from "three/addons/environments/RoomEnvironment.js";

export const DURATION = 4;

export function createScene(canvas, width, height) {
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, preserveDrawingBuffer: true });
  renderer.setSize(width, height, false);
  renderer.toneMapping = THREE.ACESFilmicToneMapping;

  const scene = new THREE.Scene();
  scene.background = new THREE.Color("#10131c");
  const environment = new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment(), 0.04);
  scene.environment = environment.texture;
  scene.environmentIntensity = 0.5;

  const camera = new THREE.PerspectiveCamera(35, width / height, 0.1, 100);

  const key = new THREE.DirectionalLight("#ffe3c2", 3);
  key.position.set(-4, 5, 4);
  const rim = new THREE.DirectionalLight("#9cc4ff", 4);
  rim.position.set(4, 3, -5);
  scene.add(key, rim);

  const hero = new THREE.Mesh(
    new THREE.TorusKnotGeometry(1, 0.34, 220, 36),
    new THREE.MeshPhysicalMaterial({ color: "#c98a2b", metalness: 1, roughness: 0.28, clearcoat: 0.6 }),
  );
  scene.add(hero);

  function moveCamera(t) {
    const progress = THREE.MathUtils.smootherstep(t, 0, DURATION);
    camera.position.set(-2 + 3 * progress, 1.2, 11 - 3.5 * progress);
    camera.lookAt(0, 0, 0);
  }

  function render(t) {
    hero.rotation.set(0.25 * t, 0.7 * t, 0);
    renderer.render(scene, camera);
  }

  function resize(nextWidth, nextHeight) {
    renderer.setSize(nextWidth, nextHeight, false);
    camera.aspect = nextWidth / nextHeight;
    camera.updateProjectionMatrix();
  }

  moveCamera(0);
  return { camera, moveCamera, render, resize };
}
