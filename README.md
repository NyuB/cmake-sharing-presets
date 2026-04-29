# Shared & Checked CMakePresets.json

This repository is an example of a way to share CMakePresets.json across projects.

Teams working with multiple CMake projects may want to share CMakePresets, making shared settings and profiles available to all projects and avoiding repeated boilerplate code. To avoid copy-pasting, one could imagine downloading these presets automatically at configure time. Alas, since CMakePresets.json are read prior to any cmake processing, the cmake script itself cannot generate or fetch them.

Instead, the method demonstrated here is to check that the preset indeed corresponds to what would have been generated/fetched, and fail the build otherwise after copying the corrected content.

## Flow

```mermaid
flowchart RL
    FETCH[Retrieve preset<br/>from the canonical source]
    FETCH --> B{Local preset exists?}
    B -- No --> COPY[Write canonical to local preset]
    B -- Yes --> F{Local matches canonical?}
    F -- Yes --> G[Configure proceeds normally]
    COPY --> I[CMake Configure]
    F -- No --> H[Backup local preset<br/>Overwrite local with canonical<br/>Fail configure]
    H --> I
    I --> FETCH
```

## Project structure

The project structure and scenario is:

- [cmake_tools](cmake_tools): a folder emulating a remote repository where the presets can be shared. In a real-life use case this folder would be absent (see [Adapting to your project](#adapting-to-your-project) below).
- [cmake](cmake): the folder where the shared presets will be downloaded, here [cmake/base.json](cmake/base.json) is a preset file meant to be included by project-specific presets. This file could be gitignored as it is generated anyway, or kept for readability and bootstrapping (the first run could need a preset to generate the presets :P).
- [CMakePresets.json](CMakePresets.json): project-specific presets. In real-life, this is where the settings that are not shared across projects would be configured.
- [CMakeLists.txt](CMakeLists.txt): the only interesting parts are the `files_match_or_reconfigure` definition and calls. It takes care of generating [cmake/base.json](cmake/base.json) (here by fetching it from [cmake_tools](cmake_tools) but it could be by any other means) and ensuring it matches the current file.
- [lib/](lib) and [app/](app): placeholder targets, only present to make this a buildable example.

## Try it

- `cmake --preset "Clang+Ninja"`
  + everything ok
- now edit cmake/base.json and run again `cmake --preset "Clang+Ninja"`
  + the build fails, and your edited [cmake/base.json](cmake/base.json) is overwritten with the correct content fetched from [cmake_tools](cmake_tools).
- run `cmake --preset "Clang+Ninja"` once more
  + configure now succeeds, since the local preset matches the canonical one again.

## Adapting to your project

In a real setup, the canonical presets live in their own repository rather than in a sibling folder. Replace the local `URL` in [CMakeLists.txt](CMakeLists.txt) with a pointer to your shared-tools repository, e.g.:

```cmake
FetchContent_Declare(
    cmake_tools
    GIT_REPOSITORY https://example.com/your-org/cmake-tools.git
    GIT_TAG        main
)
```

Everything else (the `files_match_or_reconfigure` call, the local `cmake/base.json`, the project-specific `CMakePresets.json`) stays the same.
 

