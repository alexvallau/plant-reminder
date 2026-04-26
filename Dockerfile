# ─────────────────────────────────────────
# Stage 1 : Compilation
# ─────────────────────────────────────────
FROM golang:1.26-alpine AS builder

# Outils nécessaires pour compiler avec SQLite (cgo requis)
RUN apk add --no-cache gcc musl-dev sqlite-dev

WORKDIR /app

# On copie d'abord les fichiers de dépendances
# pour profiter du cache Docker si le code change mais pas les deps
COPY go.mod go.sum ./
RUN go mod download

# Ensuite on copie le reste du code source
COPY . .

# Compilation statique du binaire
RUN CGO_ENABLED=1 GOOS=linux go build -o plant-reminder .

# ─────────────────────────────────────────
# Stage 2 : Image finale (légère)
# ─────────────────────────────────────────
FROM alpine:3.20

# Librairie SQLite nécessaire au runtime
RUN apk add --no-cache sqlite-libs

WORKDIR /app

# On récupère uniquement le binaire compilé du stage précédent
COPY --from=builder /app/plant-reminder .

# Dossier qui sera monté comme volume (BDD + photos)
RUN mkdir -p /app/data/photos

EXPOSE 8080

CMD ["./plant-reminder"]
