--!strict
-- «Cómo jugar» (Fase 17 §3.3): ayuda de pasajero y de conductor (§11.1) con los controles del
-- dispositivo detectado. Solo construye; quien la abre conecta «Volver».

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- FindFirstChild primero: así el módulo también carga en las pruebas con Lune. Los scripts que
-- lo requieren ya esperaron a Compartido; sus módulos llegan con él.
local Compartido = (
    ReplicatedStorage:FindFirstChild("Compartido") or ReplicatedStorage:WaitForChild("Compartido")
) :: typeof(ReplicatedStorage.Compartido)
local Textos = require(Compartido.Textos)

local Componentes = require(script.Parent.Componentes)
local Tema = require(script.Parent.Tema)

local ComoJugar = {}

export type Dispositivo = "pc" | "celular" | "mando"
export type Refs = { raiz: Frame, volver: TextButton }

-- Textos de controles por dispositivo: título, pasajero y conductor.
function ComoJugar.controles(d: Dispositivo): (string, string, string)
    if d == "celular" then
        return Textos.ayuda.controlesTactil, Textos.ayuda.pasajeroTactil, Textos.cabina.ayudaCelular
    elseif d == "mando" then
        return Textos.ayuda.controlesMando, Textos.ayuda.pasajeroMando, Textos.cabina.ayudaMando
    end
    return Textos.ayuda.controlesTeclado, Textos.ayuda.pasajeroTeclado, Textos.cabina.ayudaPC
end

function ComoJugar.construir(padre: Instance, d: Dispositivo): Refs
    local raiz = Componentes.tarjeta(
        padre,
        "ComoJugar",
        { ancho = Tema.ancho.ayuda, alto = UDim.new(0.92, 0), altoMax = 560, acento = Tema.acento("A") }
    )
    raiz.Visible = false
    Componentes.etiqueta(raiz, Textos.ayuda.titulo, "titulo")
    -- Contenido desplazable: en el teléfono chico no cabe completo.
    -- El cuerpo ocupa lo que dejan el título, los avisos y el botón (100 pt).
    local cuerpo = Componentes.desplazable(raiz, "Cuerpo", UDim.new(1, -100))
    local titulo, pasajero, conductor = ComoJugar.controles(d)
    Componentes.etiqueta(cuerpo, Textos.ayuda.pasajero, "subtitulo")
    Componentes.etiqueta(cuerpo, Textos.inicio.ayudaPasajero)
    Componentes.etiqueta(cuerpo, titulo, "secundario")
    Componentes.etiqueta(cuerpo, pasajero)
    Componentes.etiqueta(cuerpo, Textos.ayuda.conductor, "subtitulo")
    Componentes.etiqueta(cuerpo, Textos.inicio.ayudaConductor)
    Componentes.etiqueta(cuerpo, titulo, "secundario")
    Componentes.etiqueta(cuerpo, conductor)
    local volver = Componentes.boton(raiz, Textos.ayuda.volver, { variante = "secundario" })
    return { raiz = raiz, volver = volver }
end

return ComoJugar
