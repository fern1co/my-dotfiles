#!/usr/bin/env bash
# ~/.config/sketchybar/plugins/k8s.sh
# Contexto + namespace + health dot

source "$HOME/.config/sketchybar/colors.sh"

CTX=$(kubectl config current-context 2>/dev/null)

if [[ -z "$CTX" ]]; then
  sketchybar --set k8s label="—" label.color=$DIM
  sketchybar --set k8s_dot drawing=off
  exit 0
fi

NS=$(kubectl config view --minify -o jsonpath='{..namespace}' 2>/dev/null)
NS=${NS:-default}

# Acortar contextos largos (ej. arn:aws:eks:us-east-1:.../cluster -> cluster)
SHORT_CTX=$(echo "$CTX" | sed -E 's|^arn:aws:eks:[^/]+/||' | cut -c1-20)

# Health: si todos los nodos están Ready -> verde, si no -> warn
DOT_COLOR=$OK
if ! kubectl get nodes &>/dev/null; then
  DOT_COLOR=$DIM
elif [[ -n $(kubectl get nodes --no-headers 2>/dev/null | awk '$2!="Ready"') ]]; then
  DOT_COLOR=$WARN
fi

sketchybar --set k8s label="${SHORT_CTX} / ${NS}" label.color=$FG
sketchybar --set k8s_dot drawing=on label.color=$DOT_COLOR
