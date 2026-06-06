# Atenea

Plataforma móvil para comerciantes ambulantes de CDMX. Conecta vendedores informales (tacos, tamales, helados, artesanías, etc.) con clientes locales mediante ubicación en tiempo real, rutas inteligentes y registro asistido por IA.

---

## Stack

| Capa | Tecnología |
|------|-----------|
| Frontend | SwiftUI · iOS 26+ |
| Mapas | Mapbox SDK (navegación, rutas, marcadores) |
| IA / Chat | Claude API (`claude-haiku-4-5-20251001`, `claude-sonnet-4-5`) |
| Backend (planeado) | AWS Amplify · Cognito · AppSync · DynamoDB · S3 |
| Geolocalización (planeado) | Amazon Location Service |
| Comunicación P2P | Apple NearbyInteraction + MultipeerConnectivity |
| AR | RealityKit + ARKit |
| Pagos | Stripe (demo) |
| Comunidad | Mastodon API |
| Apple Watch | WatchKit (watchAtenea target) |
| Live Activities | Dynamic Island — NavigationActivityAttributes |
| Siri / Shortcuts | App Intents |
| Spotlight | CoreSpotlight |

---

## Perfiles de usuario

### Comerciante
- Registro de negocio guiado por ARIA (chat IA con Claude Haiku)
- Dashboard de inteligencia de negocio (BusinessRadarView)
- Trazado de rutas de venta sobre Mapbox
- Alertas de clientes cercanos en tiempo real (Radar)
- Timbre digital — avisa a clientes cuando el comerciante pasa cerca
- Panel de ventas y estadísticas
- Transmisión de presencia via Bluetooth/WiFi mesh
- Registro de ubicación en tiempo real (Presence)

### Cliente
- Mapa en tiempo real con marcadores de comerciantes cercanos
- Navegación turn-by-turn hasta el comerciante
- Chat con IA para recomendaciones (Claude)
- Mensajería directa comerciante–cliente
- Sistema de reputación y reseñas (StreetCred)
- Escáner AR de negocios
- Accesibilidad: alto contraste, 4 modos de daltonismo, TTS, tamaño de texto ajustable
- Soporte Apple Watch háptico

### Administrador
- Panel Staff con gestión de emergencias
- Visibilidad de la plataforma completa

---

## Arquitectura

```
atenea/
├── App/                        # Entry point (ios_navigationApp.swift)
├── Core/
│   ├── Config/                 # APIConfiguration (Claude, Mapbox, Stripe)
│   ├── Extensions/
│   ├── Managers/               # Singletons globales
│   ├── Models/
│   ├── Services/               # Biometric, QR, Keychain, Mapbox, Mastodon, Supabase
│   ├── Theme/                  # Colores SEDECO (sedecoRed, sedecoGold, sedecoInk)
│   ├── Utilities/
│   └── ContentView.swift       # Controlador de flujo principal
├── Features/
│   ├── Auth/                   # Login, Onboarding, ARIA chat, BusinessRadar
│   ├── Map/                    # MainMapView, Mapbox, rutas, búsqueda
│   ├── Home/                   # HomeView (cliente y comerciante)
│   ├── Community/              # Feed Mastodon, filtros, posts
│   ├── Chat/                   # Chat Claude (UltraThink + simple)
│   ├── Radar/                  # Descubrimiento de comerciantes cercanos
│   ├── Presence/               # Transmisión de ubicación en tiempo real
│   ├── Timbre/                 # Sistema de timbre digital
│   ├── DemandZones/            # Mapa de calor de demanda
│   ├── Merchant/               # Panel comerciante, productos, rutas
│   ├── Payment/                # Flujo de venta con Stripe
│   ├── Reputation/             # ReputationView
│   ├── StreetCred/             # Sistema de reputación/badges
│   ├── Profile/                # Perfil de usuario
│   ├── Settings/               # Configuración, idioma, accesibilidad
│   ├── AR/                     # Escáner RealityKit
│   ├── Staff/                  # Panel administrador
│   ├── AppIntents/             # Siri Shortcuts
│   ├── LiveActivities/         # Dynamic Island navegación
│   ├── Spotlight/              # Indexación CoreSpotlight
│   ├── Accessibility/          # Modos de accesibilidad
│   ├── Menu/                   # SidebarPushMenuContainer
│   └── TabBar/                 # SimpleTabBar (3 tabs)
└── Managers/                   # NavigationStateManager
```

### Singletons clave

| Manager | Responsabilidad |
|---------|----------------|
| `UserManager` | Estado de sesión, roles, logout |
| `NavigationStateManager` | Estado de navegación activa |
| `MenuStateManager` | Apertura/cierre del menú lateral |
| `RadarService` | Descubrimiento Bluetooth de comerciantes |
| `PresenceManager` | Transmisión de ubicación mesh |
| `TimbreManager` | Timbre digital |
| `EmergencyModeManager` | Modo SOS sin internet |
| `LanguageManager` | 25+ idiomas, RTL |
| `AccessibilitySettingsManager` | Contraste, daltonismo, TTS |

---

## Flujo de navegación

```
SplashScreen → Onboarding → Login → RoleSelection
                                         ↓
                              ContentView (TabBar)
                              ├── Tab 0: HomeView
                              ├── Tab 1: MainMapView (Mapbox)
                              └── Tab 2: CommunityView
```

Para comerciantes nuevos:
```
Login → MerchantOnboardingChatView (ARIA / Claude Haiku)
     → BusinessRadarView (análisis de viabilidad)
     → HomeView comerciante
```

---

## ARIA — Asistente de Registro con IA

`SecretarIAService.swift` — conversación multi-turn con Claude Haiku para registrar el negocio del comerciante.

- Extrae: nombre del negocio, tipo, movilidad, tamaño, descripción
- Formato de extracción: `[[EXTRACTED:{...}]]` y `[[COMPLETE:true]]` en la respuesta
- Primer mensaje siempre es `"user"` (requerimiento de la API de Claude)
- 400 max_tokens, timeout 30s, 3 reintentos ante error -1005

---

## BusinessRadarView

Vista de inteligencia de negocio mostrada al completar el registro.

- Score de viabilidad (0–100) con barra animada
- 4 métricas: Demanda, Competencia, Accesibilidad, Tendencia
- Zonas calientes CDMX recomendadas según tipo de negocio
- Colonia, alcaldía, % de demanda por zona
- Insight personalizado generado con los datos del comerciante

---

## Sistema de Emergencias (SOS Mesh)

Sin necesidad de internet ni celular:
- `NearbyInteractionManager` — detección de dispositivos Apple cercanos
- `MultipeerConnectivity` — red mesh entre usuarios
- Alerta SOS propaga entre dispositivos en cadena
- `EmergencyGlowOverlay` — borde rojo pulsante en toda la UI

---

## Configuración

### API Keys (Info.plist o UserDefaults)

| Key | Uso |
|-----|-----|
| `CLAUDE_API_KEY` | ARIA chat + UltraThink |
| Mapbox token | Mapa, rutas, geocoding |
| Stripe (demo) | Flujo de pago — **no usar en producción** |

### Idiomas soportados
25 idiomas: es, en, fr, de, it, pt, ja, ko, zh-Hans, ar, hi, ru, tr, pl, nl, id, vi, th, el, fa, ur, bn, mr, ta, te, sw

---

## Roles de usuario (hardcodeados para demo)

| Email | Rol |
|-------|-----|
| `emi@` | Cliente |
| `sebas@` | Comerciante |
| `don.taco@` | Comerciante |

---

## Apple Watch

Target `watchAtenea` — `xyz.KOmbo.watchAtenea.watchkitapp`  
watchOS 26.0+

---

## Pendientes

- [ ] Backend real: AWS Amplify / Cognito / AppSync / DynamoDB
- [ ] Amazon Location Service (geofencing, rutas serverless)
- [ ] Activar Live Activities en producción
- [ ] Mover Stripe secret key al backend
- [ ] Tests unitarios e integración
