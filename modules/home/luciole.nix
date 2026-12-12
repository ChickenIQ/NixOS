{
  flake.homeModules.luciole =
    { inputs, lib, ... }:
    {
      imports = [ inputs.luciole.homeModules.default ];
      xdg.mimeApps.defaultApplications = lib.genAttrs [
        "inode/directory"
        "application/x-bzip2-compressed-tar"
        "application/x-bzip-compressed-tar"
        "application/x-zstd-compressed-tar"
        "application/x-xz-compressed-tar"
        "application/x-compressed-tar"
        "application/x-rar-compressed"
        "application/x-7z-compressed"
        "application/vnd.rar"
        "application/x-bzip2"
        "application/x-rar"
        "application/x-tar"
        "application/gzip"
        "application/x-xz"
        "application/zstd"
        "application/zip"
      ] (_: [ "dev.noctalia.luciole.desktop" ]);

      programs.luciole = {
        enable = true;

        settings.browser = {
          single_click_location_edit = true;
          show_new_folder_button = false;
          always_show_status_bar = true;
          always_show_tab_bar = false;
          show_sidebar_button = false;
          show_sort_button = false;
          show_view_switch = false;
          remember_recent = false;
          browse_archives = false;
          typing_mode = "filter";
          show_network = false;
          show_preview = false;
          show_emblems = false;
          grid_icon_size = 64;
          sidebar_width = 190;
          show_recent = false;
          show_hidden = true;
          view_mode = "grid";
          sort_by = "type";
        };
      };
    };
}
