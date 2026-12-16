--!strict
-- Créditos (Fase 17 §3.5): atribuciones de datos (H-34, docs/atribuciones.md), aviso de proyecto
-- no afiliado (H-38) y versión con el hash de los datos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- FindFirstChild primero: así el módulo también carga en las pruebas con Lune. Los scripts que
-- lo requieren ya esperaron a Compartido; sus módulos llegan con él.
local Compartido = (
    ReplicatedStorage:FindFirstChild("Compartido") or ReplicatedStorage:WaitForChild("Compartido")
) :: typeof(ReplicatedStorage.Compartido)
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)
local Textos = require(Compartido.Textos)

local Componentes = require(script.Parent.Componentes)
local Tema = require(script.Parent.Tema)

local Creditos = {}

export type Refs = { raiz: Frame, volver: TextButton }

-- Los párrafos de atribución, en orden.
function Creditos.parrafos(): { string }
    local c = Textos.creditos
    return { c.red, c.mapa, c.relieve, c.cielos, c.audio, c.codigo, c.marca }
end

function Creditos.version(): string
    return Textos.f(
        Textos.creditos.version,
        { version = Config.v.VersionJuego, hash = DatosRed.Meta.hashDatos }
    )
end

function Creditos.construir(padre: Instance): Refs
    local raiz = Componentes.tarjeta(
        padre,
        "Creditos",
        { ancho = Tema.ancho.ayuda, alto = UDim.new(0.92, 0), altoMax = 560, acento = Tema.acento("A") }
    )
    raiz.Visible = false
    Componentes.etiqueta(raiz, Textos.creditos.titulo, "titulo")
    local aviso = Componentes.aviso(raiz, Textos.resoluciones.creditosNoAfiliado, "alerta")
    aviso.Name = "NoAfiliado"
    -- El cuerpo ocupa lo que dejan el título, los avisos y el botón (200 pt).
    local cuerpo = Componentes.desplazable(raiz, "Cuerpo", UDim.new(1, -200))
    Componentes.etiqueta(cuerpo, Textos.creditos.datos, "subtitulo")
    for _, p in Creditos.parrafos() do
        Componentes.etiqueta(cuerpo, p, "pequeno")
    end
    Componentes.etiqueta(raiz, Creditos.version(), "secundario")
    local volver = Componentes.boton(raiz, Textos.ayuda.volver, { variante = "secundario" })
    return { raiz = raiz, volver = volver }
end

return Creditos
