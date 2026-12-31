# Blender asset workflow — THE LOST FAMILY

The browser edition can load Blender-exported **glTF Binary (.glb)** models through the Three.js GLTFLoader.

## Prepare a model in Blender

1. Model to real-world scale (1 Blender unit = 1 metre).
2. Apply transforms with **Object → Apply → All Transforms**.
3. UV unwrap the mesh. Avoid overlapping UVs for baked texture maps.
4. Use Principled BSDF materials. Keep Base Color, Metallic, Roughness, Normal and Ambient Occlusion textures connected to their matching Principled BSDF inputs.
5. Pack or keep texture images beside the .blend file before export.
6. Use **File → Export → glTF 2.0** and choose **glTF Binary (.glb)**. Enable materials, image textures, normals, tangents when normal maps are used, and animations when needed.
7. Put the exported file in `assets/blender/`.

## Load a GLB in the browser build

After the game has loaded, the helper is available as:

```js
window.TLFLoadBlenderGLB("assets/blender/village_house.glb", {
  x: -10,
  y: 0,
  z: -7,
  scale: 1
});
```

The loader enables casting and receiving shadows on loaded meshes. Standard glTF PBR materials and embedded image textures are handled by GLTFLoader.

## Rendering notes

The browser renderer generates procedural albedo, tangent-space normal, roughness and AO maps for procedural scene materials. It also uses instanced grass, a shader sky/cloud layer, GPU-driven dust/mist particles, soft directional shadow maps, optional SSAO/SSR and motion trails, bloom, and color grading.

Real-time physically-correct global illumination and full ray-traced subsurface scattering are not available in this lightweight WebGL build. Bounce lights and foliage transmission/sheen are used as lower-cost visual approximations. Planar water reflection is used where the Reflector addon is available; animated caustics are a shader effect.
