# Omni-Tribo

Aplicativo Flutter de gamificação da cidadania ativa. Os usuários recebem missões sociais hiperlocais — entregas solidárias, coleta de recicláveis, mutirões comunitários — ganham XP, BRL e tokens, e evoluem dentro de uma tribo do bairro.

**Projeto acadêmico — PBL 4 | FIAP 2026**  
Renan Kaique · RM 555833

---

## Stack

| Camada             | Tecnologia                                             |
| ------------------ | ------------------------------------------------------ |
| Framework          | Flutter 3 (Dart 3)                                     |
| Estado             | Provider (`ChangeNotifier`)                            |
| Banco de dados     | Cloud Firestore (com fallback em memória)              |
| Push notifications | Firebase Cloud Messaging + flutter_local_notifications |
| Mapas              | Google Maps Flutter                                    |
| APIs externas      | Open-Meteo (clima) · ViaCEP (CEP)                      |

---

## Como rodar

### Pré-requisitos

- Flutter SDK `^3.11.5` instalado e no PATH
- Android SDK ou emulador Android (API 21+)

### Passos

```bash
# 1. Clone o repositório
git clone https://github.com/seu-usuario/Omni-Tribo-PBL.git
cd "Omni-Tribo-PBL/Omni-Tribo - Flutter"

# 2. Instale as dependências
flutter pub get

# 3. Execute o app (funciona sem Firebase configurado)
flutter run
```

> **Sem `google-services.json`?** O app inicia normalmente com dados em memória (missões seed). Apenas Firestore e push real via FCM ficam inativos.

---

## Configurar Firebase / FCM

### 1. Criar projeto no Firebase Console

1. Acesse [console.firebase.google.com](https://console.firebase.google.com) e crie um projeto.
2. Adicione um **app Android** com package name `com.example.omni_tribo`.
3. Baixe o arquivo `google-services.json` gerado.

### 2. Adicionar `google-services.json`

Cole o arquivo em:

```
android/app/google-services.json
```

O `build.gradle.kts` já está configurado com o plugin `com.google.gms.google-services`.

### 3. Ativar Cloud Firestore

No Firebase Console: **Build → Firestore Database → Create database** (modo de produção ou teste).

### 4. Testar push real pelo Firebase Console

1. Execute o app em dispositivo físico ou emulador com Play Services.
2. Abra o **Logcat** e filtre por `FCM` — você verá:
   ```
   [FCM] Token (use no Console para testar push real): <TOKEN>
   ```
3. Copie o token.
4. Firebase Console → **Engage → Messaging → Send your first message**.
5. Preencha título e corpo, clique em **Send test message** e cole o token.
6. A notificação aparece mesmo com o app em primeiro plano (via `flutter_local_notifications`) e é adicionada à Central de Notificações.

### 5. Usar o botão "Simular alerta do sistema"

Não requer Firebase nem dispositivo físico:

1. Abra o app → toque no **ícone de sino** na barra superior.
2. Toque no FAB verde **"Simular alerta do sistema"**.
3. Uma notificação local é disparada imediatamente e o alerta aparece na lista.

Isso demonstra o requisito do PBL 4 — Parte 6 mesmo sem servidor configurado.

---

## iOS (informativo)

Para habilitar push no iOS:

1. Xcode → **Signing & Capabilities** → **Push Notifications**
2. Xcode → **Background Modes** → **Remote notifications**
3. Firebase Console → **Project Settings → Cloud Messaging → Apple app** → faça upload da APNs Authentication Key `.p8` (gerada no Apple Developer Portal).

O código Flutter está pronto; apenas a configuração de conta Apple é necessária.

---

## Estrutura de pastas

```
lib/
├── components/         # Widgets reutilizáveis (OmniTopBar, MissionCard …)
├── models/             # DTOs e entidades (Mission, AppAlert …)
├── repositories/       # Estado global via ChangeNotifier (Missions, Alerts …)
├── screens/            # Telas (Map, Missions, Notifications …)
├── services/           # NotificationsService (FCM + local notifications)
├── theme/              # Cores e estilos tipográficos
└── utils/              # Extensões e formatadores
```

---

## Web services integrados

| Serviço                      | Uso                                                |
| ---------------------------- | -------------------------------------------------- |
| **Cloud Firestore**          | Persistência de missões na nuvem                   |
| **Open-Meteo**               | Clima atual exibido na tela de mapa                |
| **ViaCEP**                   | Resolução de endereço por CEP na criação de missão |
| **Firebase Cloud Messaging** | Notificações push (PBL 4 — Parte 6)                |
