---
applyTo: "**/*.R"
---

# R instructions

- Add a roxygen2 documentation block immediately above every new or changed
  function, including internal functions.
- Describe the function's purpose. Document every argument with `@param` and
  the return value with `@return`.
- Add runnable `@examples` when useful; avoid examples with side effects.
- Use `@export` only for functions that are part of the public API.
- Regenerate package documentation with roxygen2 after changing function
  documentation. Do not edit generated files in `man/` or `NAMESPACE` by hand.
- Structure tests with `# ARRANGE`, `# ACT`, and `# ASSERT` sections, in that
  order.
- In scripts, do not `source()` files from the package. Load the package with
  `pkgload::load_all()` instead.
