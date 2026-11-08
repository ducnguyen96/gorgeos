{pkgs, ...}: let
  wofi-ollama = pkgs.writeShellApplication {
    name = "wofi-ollama";
    runtimeInputs = with pkgs; [ollama rofi systemd libnotify coreutils gawk gnused];
    text = ''
      WOFI_HEIGHT=130px
      WOFI_COLUMNS=5
      WOFI_LINES=1

      # Rofi config to mimic your Wofi settings
      # We use -theme-str to inject layout changes on the fly
      rofi_command=(rofi -dmenu \
                  -p Models \
                  -i \
                  -theme-str "window{height:$WOFI_HEIGHT;}" \
                  -theme-str "listview{columns:$WOFI_COLUMNS;lines:$WOFI_LINES;}" \
                  -matching fuzzy)

      # Check if ollama is running
      is_running() {
        ollama list &>/dev/null
        return $?
      }

      # Get currently running model
      get_current_model() {
        ollama ps 2>/dev/null | tail -n +2 | awk '{print $1}' | head -n 1
      }

      # Build menu options based on service status
      build_menu() {
        if is_running; then
          # Get list of available models
          models=$(ollama list 2>/dev/null | tail -n +2 | awk '{print $1}')

          current=$(get_current_model)

          if [ -z "$models" ]; then
            echo "Stop Ollama"
          else
            # Add each model to menu, mark current one
            while IFS= read -r model; do
              if [ "$model" = "$current" ]; then
                echo "󰄬 $model"
              else
                echo "$model"
              fi
            done <<<"$models"
            echo "Stop Ollama"
          fi
        else
          echo "Start Ollama"
        fi
      }

      # Main menu
      choice=$(build_menu | "''${rofi_command[@]}") || exit 0

      # Exit if no choice made
      [ -z "$choice" ] && exit 0

      # Extract just the model name (remove icon)
      model_name="''${choice#󰄬 }"

      case "$choice" in
      "Start Ollama")
        # Start ollama serve in background
        systemctl --user start ollama.service
        for _ in {1..30}; do
          if is_running; then
            notify-send "Ollama" "Started"
            exit 0
          fi
          sleep 1
        done
        notify-send "Ollama" "Timed out waiting for service"
        exit 1
        ;;

      "Stop Ollama")
        systemctl --user stop ollama.service
        notify-send "Ollama" "Stopped"
        ;;

      *)
        # User selected a model
        notify-send "Ollama" "Switching to: $model_name"

        # Stop any running models by running a simple command with the new model
        # This will automatically unload the previous model and load the new one
        echo "" | ollama run "$model_name" &>/dev/null &

        notify-send "Ollama" "Now running: $model_name"
        ;;
      esac
    '';
  };
in {
  home.packages = [wofi-ollama];
}
