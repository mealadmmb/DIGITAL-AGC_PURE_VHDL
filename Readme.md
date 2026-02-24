## Repository Overview

This repository is a **tutorial project** for learning and implementing a **Digital AGC (Automatic Gain Control)** in both **MATLAB** and **VHDL**.  
You can go through this tutorial in about 2–5 hours, depending on your background. You’ll still need to think through many parts on your own—my notes are here to guide you and make the concepts easier to follow.

### Folder structure
- **`Matlab/`**  
  Start here to understand the AGC concept and the reference algorithm.  
  Please open **`Matlab/README.md`** first — it explains the math, the simulation flow, and how the ranges are measured for fixed-point design.

- **`VHDL/`**  
  Contains the hardware-oriented implementation (RTL) of the same AGC idea, based on the MATLAB model and fixed-point considerations.   
  **Note: You have to change the address of input file in Test bench.**

**Recommended learning path:** `Matlab/README.md` → run MATLAB simulations → then move to `VHDL/`.      
## Simulation
![AGC plot](images/AGC.png)  
## Author
**Milad.M.B**