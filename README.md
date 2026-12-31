# WorkSpaceManager-MacOs

WorkspaceManager is a native macOS application that allows users to create, edit, save and restore workspace configurations directly from the macOS menu bar.

<<<<<<< HEAD

### Saving a Workspace

![Saving a Workspace](saveWorkspace.gif)

### Restoring a Workspace

![Restoring a Workspace](restoreWorkspace.gif)
=======
### Demo Saving a Workspace 

![Saving a Workspace](https://github.com/user-attachments/assets/97ac9be8-8b4a-4a1f-b182-ffda9ba28455)

### Demo Restoring a Workspace

![Restoring a Workspace](https://github.com/user-attachments/assets/81e3e144-0eb0-4ea1-9f3b-929cae5b2da3)
>>>>>>> ef802b8c1e36251f1b1bbeae75d5e20662cae6ff

## Problem & Motivation

When switching between different tasks, such as programming, studying or general browsing, I often found myself reopening the same applications and manually rearranging windows to suit my workflow.

This project was also an opportunity to explore native macOS development and learn how applications can interact with the operating system.

I finish the core of the project on the 31st of December 2026. I am about to turn 19. I have no job, nothing to my name. 
Next year, I promise I will make 1 million dollars in ARR and Intern at FAANG. 

## Features

- Create and delete custom workspaces.
- Save currently open applications and their window configurations.
- Restore previously saved workspaces.
- Save and load workspaces directly from the macOS menu bar.
- Persist workspace configurations between application launches.

## Screenshots

### Main Application

![Main Application](main-window.png)

### Menu Bar Integration

![Menu Bar](menu-bar.png)

<<<<<<< HEAD
=======

>>>>>>> ef802b8c1e36251f1b1bbeae75d5e20662cae6ff
## What I Learnt

### Native macOS Development

This project introduced me to Swift and SwiftUI, allowing me to develop an understanding of declarative UI development, state management and native macOS application architecture.

### MVVM Architecture

I learnt how to implement the Model-View-ViewModel (MVVM) architectural pattern to separate application logic, data models and user interface components. This helped improve the maintainability and modularity of the codebase.

### macOS Accessibility API

One of the more challenging aspects of this project was interacting with applications outside of my own. I learnt how to use the macOS Accessibility API to retrieve window information and manipulate window positions and dimensions.

This also introduced me to macOS accessibility permissions, application signing and the security restrictions associated with system-level interactions.

### Data Persistence

I learnt how to serialise and deserialise workspace configurations using Swift's Codable protocol and store them locally, allowing users to retain their saved workspaces between application launches.

### State Management

I developed an understanding of SwiftUI's reactive state management through property wrappers such as @StateObject, @ObservedObject and @Published.

Sharing a single source of truth between the main application window and menu bar allowed changes made in either interface to be reflected automatically in the other.
