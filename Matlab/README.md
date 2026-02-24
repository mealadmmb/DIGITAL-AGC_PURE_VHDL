# Digital AGC (MATLAB → FPGA/VHDL) — Tutorial Repo

This repo is a **learning/tutorial** example of a simple digital **AGC (Automatic Gain Control)**:
1) a MATLAB reference model, and  
2) an FPGA/VHDL-friendly version that avoids `sqrt()` by using **magnitude-squared**.

---

## 1) What an AGC does

AGC adjusts a scalar **gain** so the output level follows a **reference**:

- output too small → increase `gain`
- output too large → decrease `gain`

---

## 2) MATLAB reference AGC (uses magnitude)

```matlab
y(n)   = gain * x(n);
gain   = gain + mu * ( R - abs(y(n)) );
```

- `x(n)` : complex input (I/Q)
- `y(n)` : output after gain
- `R`    : **target magnitude** (amplitude)
- `mu`   : step size (adaptation speed)

This is easy in MATLAB, but `abs(y)` contains a **square-root** internally.

---

## 3) FPGA/VHDL-friendly AGC (uses |y|²)

Square-root is expensive in RTL. Instead we use:

$$
|y|^2 = \Re(y)^2 + \Im(y)^2
$$

So we also set the reference in the **power domain**:

```matlab
R = (0.5)^2;   % reference power because we use |y|^2
```

FPGA-style loop:

```matlab
y(n)    = gain * x(n);
A2      = real(y(n)) * real(y(n));
B2      = imag(y(n)) * imag(y(n));
abs2    = A2 + B2;      % |y|^2
e       = R - abs2;     % power error
temp    = mu * e;
gain    = gain + temp;
```

Signal meaning:
- `abs2`  : measured output **power**
- `e`     : **error** (reference power − measured power)
- `temp`  : update term `mu*e`
- `gain`  : AGC state

---

## 4) Why μ must be small (stability intuition)

For the power-based AGC:

$$
g(n+1)=g(n)+\mu\left(R-|y(n)|^2\right)
$$

Since \(y(n)=g(n)x(n)\):

$$
|y(n)|^2=g(n)^2|x(n)|^2
$$

Let the input power be approximately constant:

$$
P_x = |x(n)|^2
$$

Then:

$$
g(n+1)=g(n)+\mu\left(R-g(n)^2P_x\right)
$$

This recursion is stable (around the correct operating point) when:

$$
0 < \mu < \frac{1}{\sqrt{R\,P_x}}
$$

Notes:
- Larger **R** (higher target power) → **smaller** stable μ  
- Larger **P_x** (stronger input) → **smaller** stable μ  
- In practice, choose μ with margin (smaller than the bound) to reduce oscillation.

---

## 5) Why we plot all the signals (range finding for fixed-point)

In FPGA/VHDL you must choose bit-widths.  
To do that, we simulate and **plot each intermediate** to see its **min/max range**:

- `real(x)`, `real(y)` : input/output dynamic range
- `abs2`              : power range
- `e`                 : error range
- `temp = mu*e`       : update step range
- `gain`              : gain range over time

Those ranges help decide:
- how many **integer bits** (avoid overflow)
- how many **fraction bits** (precision)

This is why the MATLAB code collects:
`sim_abs2`, `sim_e`, `sim_temp`, `sim_gain` and plots them.

---

## Build order (recommended)

1. Run the MATLAB reference AGC (`abs(y)`) to understand the concept.  
2. Run the FPGA-friendly model (`Re^2 + Im^2`) to match RTL operations.  
3. Use the plots to pick fixed-point formats before writing/validating VHDL.
