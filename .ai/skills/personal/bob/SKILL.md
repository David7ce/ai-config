---
name: bob
description: Make 3D models, renders and animations from a short script with bob, a small local engine. Use for parts, objects, product renders, 3D printing (STL, 3MF, STEP) and GLB files. For editing existing Blender scenes use Blender instead.
---

# bob

bob runs on Linux. On Windows call it through WSL:

```sh
wsl -e sh -c 'cd /mnt/d/path/to/folder && ~/.local/bin/bob spec'
```

1. Read `bob spec` first: it is the whole core language. `bob spec NAME` or a topic gives the rest.
2. Write a `.pipe` script in the project folder.
3. Check it: `bob eval --preview --render preview.png scene.pipe`. Fix every warning.
4. Final: `bob eval -q --scene --render final.png --out model.glb scene.pipe`.
5. Look at the picture before saying it is done.

Not installed: run `cli/install-bob.sh` from the ai-config repository inside Linux.
