# ddcutil-bindings

Rust bindings to the [(lib)ddcutil](https://www.ddcutil.com/) library.

![docs](https://img.shields.io/docsrs/:crate/:version)


## Build dependencies

* libclang
    * Explicately set `LIBCLANG_PATH` if libclang can't be found.
* libc
    * Explicately set `BINDGEN_EXTRA_CLANG_ARGS=-I</path/to/libc/include>` if
      libc (e.g. `stdio.h` can't be found).
