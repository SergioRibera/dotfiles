{
  flake.templates = {
    rust = {
      path = ../templates/rust;
      description = "Rust application (crane + fenix)";
    };
    rust-basic-ui = {
      path = ../templates/rust-basic-ui;
      description = "Rust application with a basic UI";
    };
  };
}
