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
    roblox = {
      path = ../templates/roblox;
      description = "Roblox game synced into Studio with Rojo, Luau tooling and CLAUDE.md";
    };
  };
}
