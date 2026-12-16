--!strict
-- Pantalla inicial y menú de rol (§11.1, Fase 17). Solo construye; Pasajero.client conecta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- FindFirstChild primero: así el módulo también carga en las pruebas con Lune. Los scripts que
-- lo requieren ya esperaron a Compartido; sus módulos llegan con él.
local Compartido = (
    ReplicatedStorage:FindFirstChild("Compartido") or ReplicatedStorage:WaitForChild("Compartido")
) :: typeof(ReplicatedStorage.Compartido)
local Textos = require(Compartido.Textos)

local Componentes = require(script.Parent.Componentes)
local Tema = require(script.Parent.Tema)

local Inicio = {}

export type Refs = {
    raiz: Frame,
    estado: TextLabel,
    pasajero: TextButton,
    conductor: TextButton,
    capacitacion: TextButton,
    comoJugar: TextButton,
    creditos: TextButton,
}

-- Texto del estado del servicio a partir del atributo EventoActivo (JSON de la Fase 10).
function Inicio.textoEstado(eventoActivo: any): string
    if type(eventoActivo) == "string" and string.find(eventoActivo, '"tipo":"lluvia"', 1, true) then
        return Textos.inicio.servicioLluvia
    elseif type(eventoActivo) == "string" and eventoActivo ~= "" then
        return Textos.inicio.servicioEvento
    end
    return Textos.inicio.servicioOperacion
end

function Inicio.tipoEstado(eventoActivo: any): Componentes.TipoAviso
    return if type(eventoActivo) == "string" and eventoActivo ~= "" then "alerta" else "exito"
end

function Inicio.construir(padre: Instance): Refs
    local acento = Tema.acento("A")
    local raiz =
        Componentes.tarjeta(padre, "Inicio", { ancho = Tema.ancho.dialogo, acento = acento, centrada = true })
    Componentes.etiqueta(raiz, Textos.inicio.titulo, "titulo", true)
    Componentes.etiqueta(raiz, Textos.inicio.subtitulo, "secundario", true)
    local estado = Componentes.aviso(raiz, Textos.inicio.servicioOperacion, "exito")
    estado.Name = "Estado"
    estado.TextXAlignment = Enum.TextXAlignment.Center
    local pasajero = Componentes.boton(raiz, Textos.inicio.botonPasajero, { acento = acento })
    local conductor = Componentes.boton(raiz, Textos.inicio.botonConductor, { acento = acento })
    local f = Componentes.fila(raiz)
    local ancho = Componentes.enFila(3)
    local capacitacion =
        Componentes.boton(f, Textos.capacitacionUI.boton, { variante = "secundario", ancho = ancho })
    local comoJugar =
        Componentes.boton(f, Textos.inicio.botonComoJugar, { variante = "secundario", ancho = ancho })
    local creditos = Componentes.boton(f, Textos.creditos.boton, { variante = "secundario", ancho = ancho })
    return {
        raiz = raiz,
        estado = estado,
        pasajero = pasajero,
        conductor = conductor,
        capacitacion = capacitacion,
        comoJugar = comoJugar,
        creditos = creditos,
    }
end

function Inicio.mostrarEstado(r: Refs, eventoActivo: any)
    r.estado.Text = Inicio.textoEstado(eventoActivo)
    local fondo = if Inicio.tipoEstado(eventoActivo) == "alerta" then Tema.color.alerta else Tema.color.exito
    r.estado.BackgroundColor3 = fondo
    r.estado.TextColor3 = Tema.textoSobre(fondo)
end

return Inicio
