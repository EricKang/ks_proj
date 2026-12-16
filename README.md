# Kingsense Unity client

Unity 6 client baseline, imported on 2026-12-16. The project was originally built with Unity 2018.
Editor: **6000.3.29f1**. Startup scene: **Assets/hotupdate.unity**.
Gameplay and UI logic use Lua / ToLua.

## Clone and open

Git LFS is required for binary assets and native libraries.

    git lfs install
    git clone https://github.com/EricKang/ks_proj.git
    cd ks_proj
    git lfs pull

Open the repository directory in Unity Hub using Unity 6000.3.29f1, allow package resolution and asset import, then open Assets/hotupdate.unity.

## Contents

- Assets: client C#, Lua, Unity assets, metadata and third-party runtime plugins.
- Packages and ProjectSettings: Unity project configuration.
- LuaEncoder and tools: existing Lua and serialization build tools.
- MultipleLanguageFiles: existing language configurations and resources.
- UNITY6-MIGRATION.md: completed Unity 6 migration work and validation scope.
- WEBGL-MIGRATION-PLAN.md: proposed Lua/WebGL/Addressables migration; WebGL migration is not implemented in this baseline.

Assets/StreamingAssets is intentionally excluded and must be generated or supplied separately. Generated caches, builds, local signing keys, certificates and Unity license files are excluded. Existing third-party licenses and notices remain with their files.

## Backend dependency

The PHP game service (ReleaseEN), administration service (bg) and local Docker environment (LocalServer) are separate sibling directories and are not included in this client repository.
The local development workflow is documented in UNITY6-MIGRATION.md.
Do not expect a standalone clone to provide the backend services.

## Change history

The first commit records the current Unity 6 client as a baseline. Further changes should be committed separately so GitHub can show focused diffs.
