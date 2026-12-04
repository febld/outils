#!/bin/sh

SWAY_CONFIG=~/.config/sway/config
TMPFIC="/tmp/`basename $0`.$$"

IMG_ENTREE=/data/feb/images/20250627-Paris-MuseeOrsay-4-RosaBonheur-LabourageNivernais.png
IMG_SORTIE=/data/feb/images/20250627-Paris-MuseeOrsay-4-RosaBonheur-LabourageNivernais-MENU.png
TXT_FONT=Liberation-Mono-Bold
TXT_TAILLE=24
TXT_COULEUR=white
TXT_MARGE_GAUCHE_PX=300
TXT_MARGE_HAUTE_PX=100

#
# Génération du menu SWAY par awk
#
awk '
    BEGIN {
      codes["Return"] = "Entrée";   codes["Escape"] = "Échap"
      codes["Shift"] = "Maj";       codes["Control"] = "Ctrl"
      codes["space"] = "espace";    codes["Tab"] = "Tab"
      codes["left"] = "gauche";     codes["Left"] = "FlècheGauche"
      codes["right"] = "droite";    codes["Right"] = "FlècheDroite"
      codes["up"] = "haut";         codes["Up"] = "FlècheHaut"
      codes["down"] = "bas";        codes["Down"] = "FlècheBas"
      codes["quotedbl"] = "\"";
      codes["guillemotleft"] = "«";   codes["guillemotright"] = "»";
      codes["parenleft"] = "(";       codes["parenright"] = ")"
      codes["guillemotgauche"] = "«"; codes["guillemotdroite"] = "»";
      codes["parengauche"] = "(";     codes["parendroite"] = ")"
      codes["at"] = "@"
      codes["slash"] = "/";         codes["backslash"] = "\\"
      codes["minus"] = "-";         codes["plus"] = "+";
      codes["asterisk"] = "*";
    }
    #
    # analyse les lignes de type "set" pour récupérer les variables et leurs valeurs
    #
    /^[[:space:]]*set[[:space:]]+/ {
      sub(/^[[:space:]]*set[[:space:]]+/, "")
      setg = $1
      sub(/^[^[:space:]]+[[:space:]]+/, "")
      setd = $0
      variables[setg] =  setd
    }
    #
    # analyse les lignes de type "bind" pour récupérer les touches et leurs actions
    #
    /^[[:space:]]*bind(sym|code)[[:space:]]/ {
      sub(/^[[:space:]]*bind(sym|code)[[:space:]]+/, "")
      sub(/\$mod/, "SUPER")

      # récupération de la partie gauche et nettoyage dans la ligne principale
      gauche = $1
      gsub(/\+/, " + ", gauche)
      sub(/^[^[:space:]]+[[:space:]]+/, "")

      # récupération de la partie droite
      droite = $0

      # indentation pour les touches ne commençant pas par SUPER (ex: mode "resize")
      if ( gauche !~ /^SUPER/ ) {
        gauche = "  " gauche
        droite = "  " droite
      }

      # substitution des variables dans les parties gauche et droite
      for (v in variables) {
        gsub("\\"v, variables[v], gauche)
        gsub("\\"v, variables[v], droite)
      }

      # substitutions spécifiques pour certaines commandes
      sub(/^.*ofi_cmd.*$/, "menu (rofi)", droite)
      sub(/^.* exit sway.*$/, "quit", droite)
      sub(/^.*exec foot.*$/, "terminal (foot)", droite)

      # substitutions des codes de touches par leur traduction
      for (c in codes) {
        sub(c, codes[c], gauche)
        sub(" "c, " "codes[c], droite)
      }

      # substitutions des commandes de droite par leur traduction
      sub("move container to workspace number", "déplacer la fenêtre vers le bureau", droite)
      sub("workspace number", "bureau", droite)
      sub("workspace", "bureau", droite)
      sub("move container to", "déplacer la fenêtre vers le", droite)
      sub("floating toggle", "basculer la fenêtre en mode flottant/tuilé", droite)k
      sub("fullscreen", "basculer la fenêtre en mode plein écran", droite)
      sub("move scratchpad", "aller dans le scratchpad (cache des fenêtres flottantes)", droite)
      sub("scratchpad show", "afficher le scratchpad (cache des fenêtres flottantes)", droite)
      sub("move", "déplacement de la fenêtre vers :", droite)
      sub("layout toggle all", "basculer le layout de toutes les fenêtres", droite)
      sub("focus mode_toggle", "sélection de la dernière fenêtre flottante/tuilée", droite)
      sub("focus", "sélection de la fenêtre", droite)
      sub("splith", "division horizontale", droite)
      sub("splitv", "division verticale", droite)
      sub("resize shrink width",  "réduction de la largeur de    : ", droite)
      sub("resize grow width",    "augmentation de la largeur de : ", droite)
      sub("resize shrink height", "réduction de la hauteur de    : ", droite)
      sub("resize grow height",   "augmentation de la hauteur de : ", droite)

      # calcul des tailles max à gauche et droite pour affichage final
      n++
      g[n] = gauche
      d[n] = droite
      if (length(gauche) > max_g) max_g = length(gauche)
      if (length(droite) > max_d) max_d = length(droite)
    }
    END {
      # affichage final
      if ( "$DispositionClavier" in variables ) {
        printf "RACCOURCIS SWAY (pour disposition clavier : %s)\n\n", variables["\$DispositionClavier"]
      }
      else {
        printf "RACCOURCIS SWAY\n\n"
      }
      lignes = int( (n+1) / 2 )
      for ( i = 1; i <= lignes; i++ ) {
        j = i + lignes
        printf "%-*s  %-*s", max_g, g[i], max_d, d[i]

        if ( j <= n )
         printf "  |        %-*s  %s\n", max_g, g[j], d[j]
      }
    }
  ' "$SWAY_CONFIG" > $TMPFIC

#
# Intégration du menu de raccourci SWAY dans une image
#
#magick -size 1920x1080 xc:'#101820' \
magick "$IMG_ENTREE" \
     -font "$TXT_FONT" -pointsize "$TXT_TAILLE" -fill ${TXT_COULEUR} \
     -gravity northwest -annotate +${TXT_MARGE_GAUCHE_PX}+${TXT_MARGE_HAUTE_PX} "$(cat $TMPFIC)" \
     "$IMG_SORTIE"