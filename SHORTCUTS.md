cd ~/Introot

cat << 'EOF' > SHORTCUTS.md
# Guide des Raccourcis — Introot (`sxhkd` & `bspwm`)

La touche **`Super`** correspond à la touche **Windows** (ou **Cmd**).

---

## 1. Applications & Terminaux
| Raccourci | Action |
| :--- | :--- |
| `Super + Entrée` | Ouvrir le terminal principal (**Kitty**) |
| `Super + Alt + Entrée` | Ouvrir le terminal secondaire (**Alacritty**) |
| `Super + d` | Ouvrir le lanceur d'applications (**Rofi**) |
| `Super + Shift + Entrée` | Ouvrir le lanceur d'applications (**Rofi**) |
| `Super + b` | Ouvrir le navigateur web |
| `Super + F1` | Afficher l'antisèche des raccourcis |

---

## 2. Gestion des Fenêtres
| Raccourci | Action |
| :--- | :--- |
| `Super + w` | Fermer la fenêtre active |
| `Super + Shift + q` | Forcer l'arrêt (`kill`) de la fenêtre active |
| `Super + Flèches` (ou `h/j/k/l`) | Déplacer le focus entre les fenêtres |
| `Super + Shift + Flèches` (ou `H/J/K/L`) | Déplacer la fenêtre active |
| `Super + t` | Remettre la fenêtre en mode mosaïque (*tiled*) |
| `Super + s` | Basculer la fenêtre en mode flottant (*floating*) |
| `Super + f` | Basculer en mode plein écran (*fullscreen*) |
| `Super + m` | Basculer en mode monocle (une fenêtre maximisée) |

---

## 3. Redimensionnement
| Raccourci | Action |
| :--- | :--- |
| `Super + Alt + Flèches` (ou `h/j/k/l`) | Agrandir la fenêtre dans une direction |
| `Super + Alt + Shift + Flèches` (ou `H/J/K/L`) | Réduire la fenêtre dans une direction |
| `Super + Clic Gauche` (maintenu) | Déplacer une fenêtre flottante à la souris |
| `Super + Clic Droit` (maintenu) | Redimensionner une fenêtre flottante à la souris |

---

## 4. Bureaux Virtuels (Workspaces 1 à 6)
| Raccourci | Action |
| :--- | :--- |
| `Super + 1` à `Super + 6` | Basculer vers le bureau `1` à `6` |
| `Super + Shift + 1` à `Super + Shift + 6` | Envoyer la fenêtre active vers le bureau `1` à `6` |
| `Super + Tab` | Revenir au bureau précédent |

---

## 5. Système & Session
| Raccourci | Action |
| :--- | :--- |
| `Super + Escape` | Recharger la configuration des raccourcis (`sxhkd`) |
| `Super + Alt + r` | Recharger `bspwm` et `polybar` |
| `Super + Alt + q` | Quitter `bspwm` (retour à l'écran de connexion) |
| `Print` (Impr. Écran) | Prendre une capture d'écran |
EOF
