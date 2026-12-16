--!strict
-- Menú de pruebas (§11.5, Fase 17): solo para Studio y Config.AdministradoresPrueba (el servidor
-- marca PuedeProbar y revisa cada acción). Plegado tras un botón «Pruebas» para no tapar la
-- pantalla del teléfono; la lista se desplaza.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- FindFirstChild primero: así el módulo también carga en las pruebas con Lune. Los scripts que
-- lo requieren ya esperaron a Compartido; sus módulos llegan con él.
local Compartido = (
    ReplicatedStorage:FindFirstChild("Compartido") or ReplicatedStorage:WaitForChild("Compartido")
) :: typeof(ReplicatedStorage.Compartido)
local Textos = require(Compartido.Textos)

local Componentes = require(script.Parent.Componentes)
local Tema = require(script.Parent.Tema)

local MenuPruebas = {}

-- Acciones con botón, en orden: primero las de §11.5, después las de fases anteriores.
MenuPruebas.ACCIONES = {
    { accion = "irAuditorio", texto = Textos.pruebas.irAuditorio },
    { accion = "irJamaica", texto = Textos.pruebas.irJamaica },
    { accion = "irCorredorB", texto = Textos.pruebas.irCorredorB },
    { accion = "volverPantitlan", texto = Textos.pruebas.volverPantitlan },
    { accion = "activarLluvia", texto = Textos.pruebas.activarLluvia },
    { accion = "activarObjeto", texto = Textos.pruebas.activarObjeto },
    { accion = "cambiarEscala", texto = Textos.pruebas.cambiarEscala },
    { accion = "registrarMedicion", texto = Textos.pruebas.registrarMedicion },
    { accion = "irEstacion", texto = Textos.pruebas.irEstacion },
    { accion = "cambiarHipotesis", texto = Textos.pruebas.cambiarHipotesis },
    { accion = "acelerarReloj", texto = Textos.pruebas.acelerarReloj },
    { accion = "forzarPico", texto = Textos.pruebas.forzarPico },
    { accion = "alternarDBO", texto = Textos.pruebas.alternarDBO },
    { accion = "alternarMarchaSeguridad", texto = Textos.pruebas.alternarMarchaSeguridad },
    { accion = "iniciarRecorrido", texto = Textos.pruebas.iniciarRecorrido },
    { accion = "capaDepuracion", texto = Textos.pruebas.capaDepuracion },
}

export type Refs = {
    abrir: TextButton,
    raiz: Frame,
    escala: TextLabel,
    hipotesis: TextLabel,
    reloj: TextLabel,
    botones: { [string]: TextButton },
    cerrar: TextButton,
}

function MenuPruebas.construir(padre: Instance): Refs
    -- Botón para abrir: a la izquierda, a media altura (lejos de la botonera del pasajero).
    local caja = Componentes.tarjeta(padre, "AbrirPruebas", {
        ancho = 120,
        fraccion = 0.3,
        posicion = UDim2.new(0, Tema.margen, 0.5, 0),
        ancla = Vector2.new(0, 0.5),
        transparente = true,
    })
    local abrir = Componentes.boton(caja, Textos.hud.pruebas, { variante = "secundario" })
    local raiz = Componentes.tarjeta(padre, "MenuPruebas", {
        ancho = 320,
        fraccion = 0.5,
        alto = UDim.new(0.94, 0),
        altoMax = 640,
        posicion = UDim2.new(0, Tema.margen, 0.5, 0),
        ancla = Vector2.new(0, 0.5),
    })
    raiz.Visible = false
    Componentes.etiqueta(raiz, Textos.pruebas.titulo, "subtitulo")
    local escala = Componentes.etiqueta(raiz, "", "pequeno")
    local hipotesis = Componentes.etiqueta(raiz, "", "pequeno")
    local reloj = Componentes.etiqueta(raiz, "", "pequeno")
    -- Título 26 + tres líneas de 20 + cerrar 44 + cinco separaciones de 8.
    local lista = Componentes.desplazable(raiz, "Acciones", UDim.new(1, -170))
    local botones: { [string]: TextButton } = {}
    for _, a in MenuPruebas.ACCIONES do
        botones[a.accion] = Componentes.boton(lista, a.texto, { tamanoTexto = Tema.texto.pequeno })
    end
    local cerrar = Componentes.boton(raiz, Textos.pasajeroUI.cerrar, { variante = "secundario" })
    return {
        abrir = abrir,
        raiz = raiz,
        escala = escala,
        hipotesis = hipotesis,
        reloj = reloj,
        botones = botones,
        cerrar = cerrar,
    }
end

return MenuPruebas
