# GuIA - Equipo Suptis (SEDECO CDMX)

## Descripcion General del Proyecto

GuIA es una plataforma web inteligente disenada para mitigar la saturacion burocratica en la Secretaria de Desarrollo Economico de la Ciudad de Mexico (SEDECO). El sistema automatiza la lectura, clasificacion, validacion y dictaminacion de expedientes de tramites economicos mediante el uso de Inteligencia Artificial (IA), manteniendo en todo momento al funcionario en control del proceso bajo el esquema de "Man-in-the-Loop". 

Adicionalmente, integra un Simulador de Viabilidad (Radar CDMX) para emprendedores, el cual valida datos de negocios frente a fuentes oficiales como el SAT y el DENUE (INEGI).

## Propuesta de Valor

1. Eficiencia Operativa: Reduce el tiempo de procesamiento de expedientes de dias a segundos mediante la automatizacion del analisis documental.
2. Transparencia de Razonamiento (XAI): El sistema proporciona explicaciones detalladas sobre los criterios utilizados por la IA antes de emitir cualquier sugerencia.
3. Supervision Humana Obligatoria: La IA propone escenarios y borradores, pero jamas ejecuta acciones definitivas. El funcionario responsable puede corregir, editar o rechazar las sugerencias.
4. Simulador de Viabilidad de Negocios (Radar CDMX): Permite a los ciudadanos validar la viabilidad de sus negocios mediante la comparacion de sus datos (giro, RFC, ubicacion) con bases de datos oficiales.

## Arquitectura y Modulos Implementados

### 1. Simulador de Viabilidad (Radar CDMX)
- Validacion de Identidad Empresarial: Conexion con bases de datos locales y externas para validar RFCs.
- Analisis de Entorno (DENUE): Consulta de unidades economicas cercanas del mismo giro, utilizando datos de INEGI.
- Evaluacion de Agentes (LangGraph): Flujos de trabajo de IA que filtran groserias, validan la congruencia del negocio y analizan la viabilidad de apertura basandose en datos capturados.

### 2. Portal Ciudadano
- Asistente Conversacional: Chatbot que detecta el tipo de tramite requerido (ej. aviso de funcionamiento, licencia de alcohol), lista los documentos necesarios y extrae informacion mediante OCR.
- Seguimiento de Tramites: Consulta de estado por folio, visualizando una linea de tiempo interactiva de los hitos del tramite.

### 3. Panel del Funcionario
- Bandeja de Entrada Inteligente: Filtrado de casos por prioridad y estado, incluyendo indicadores de tiempo restante segun el plazo legal.
- Detalle y Analisis de Caso: Visualizacion del analisis generado por los modelos de IA, documentos del expediente y generacion automatizada de borradores de respuestas oficiales.

## Stack Tecnologico

### Frontend
- Vite + React (JavaScript/TypeScript)
- GSAP para animaciones fluidas e interactivas.
- Tailwind CSS y el Design System de SEDECO para mantener consistencia visual.

### Backend
- FastAPI (Python) para exponer los endpoints principales.
- LangChain y LangGraph para orquestacion de multiples agentes inteligentes y toma de decisiones.
- Uvicorn como servidor ASGI para el despliegue del API.

### Modelos de Inteligencia Artificial
- Modelos LLM (Claude, Groq) para analisis de viabilidad, validacion de congruencia y redaccion de textos.
- OCR para extraccion de texto de identificaciones y documentos.

## Requisitos Previos

- Node.js (v18 o superior)
- Python (3.10 o superior)
- Git

## Instalacion y Configuracion

### 1. Clonar el Repositorio
```bash
git clone https://github.com/KenBryanGuadarramaHerrera/GuIA-EquipoSuptis.git
cd GuIA-EquipoSuptis
```

### 2. Configuracion del Frontend
```bash
cd frontend
npm install
npm run dev
```
El frontend estara disponible en http://localhost:5173

### 3. Configuracion del Backend
```bash
# Crear entorno virtual e instalar dependencias
python -m venv venv

# En Windows:
venv\Scripts\activate
# En Linux/Mac:
source venv/bin/activate

pip install -r requirements.txt

# Iniciar servidor
python backend/api.py
```
El backend estara disponible en http://localhost:8000

### 4. Variables de Entorno
Asegurese de configurar los archivos `.env` correspondientes en la raiz del proyecto o en los subdirectorios con las credenciales necesarias (API Keys de Groq, Claude, etc.).

## Estructura de Directorios Principal

- `/frontend/`: Codigo fuente de la interfaz de usuario.
- `/backend/`: Logica del servidor y endpoints REST en FastAPI.
- `/nodes/`: Definicion de los agentes de LangGraph y flujos de trabajo de IA.
- `/src/radar_demo/`: Archivos base para el simulador interactivo de Radar CDMX.
