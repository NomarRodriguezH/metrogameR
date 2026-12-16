--!strict
-- Sistema visual del HUD (Fase 17 §3.1): paleta neutra con acento del color de la línea,
-- tipografía de la Fase 06 (BuilderSans de Roblox), tamaños de texto y de toque, márgenes.
-- Solo datos y funciones puras: lo usan los componentes y las pruebas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- FindFirstChild primero: así el módulo también carga en las pruebas con Lune. Los scripts que
-- lo requieren ya esperaron a Compartido; sus módulos llegan con él.
local Compartido = (
    ReplicatedStorage:FindFirstChild("Compartido") or ReplicatedStorage:WaitForChild("Compartido")
) :: typeof(ReplicatedStorage.Compartido)
local Config = require(Compartido.Config)
local DatosRed = require(Compartido.DatosRed)

local Tema = {}

Tema.color = {
    fondo = Color3.fromRGB(17, 18, 22), -- tarjetas
    superficie = Color3.fromRGB(34, 36, 43), -- botones secundarios, filas
    borde = Color3.fromRGB(74, 77, 88),
    texto = Color3.fromRGB(246, 246, 246),
    textoSecundario = Color3.fromRGB(184, 187, 196),
    exito = Color3.fromRGB(38, 150, 72),
    alerta = Color3.fromRGB(214, 150, 20),
    grave = Color3.fromRGB(196, 40, 40),
    radio = Color3.fromRGB(26, 74, 110),
    provisional = Color3.fromRGB(150, 90, 10),
}
Tema.transparencia = {
    tarjeta = 0.1,
    aviso = 0.05,
    fila = 0,
}

-- Tipografía: BuilderSans (decisión de la Fase 06). Negrita para títulos y botones; media para
-- el cuerpo.
Tema.fuenteNegrita = Font.fromEnum(Enum.Font.BuilderSansBold)
Tema.fuenteMedia = Font.fromEnum(Enum.Font.BuilderSansMedium)

-- Tamaños de texto en pt (en celular 1 offset ≈ 1 pt). Ninguno baja de 14.
Tema.texto = {
    titulo = 30,
    subtitulo = 20,
    cuerpo = 18,
    pequeno = 15,
    contador = 34,
}

Tema.toque = Config.v.TamanoToqueMinimo -- 44 × 44 pt mínimo
Tema.margen = 12 -- separación con el borde del área segura
Tema.espacio = 8 -- entre elementos de una tarjeta
Tema.relleno = 12 -- interior de una tarjeta
Tema.radio = 10 -- esquinas

-- Anchos de las tarjetas: el mínimo entre el ancho fijo y una fracción de la pantalla, para que
-- quepan en el teléfono chico (667 × 375 pt) sin tapar el centro.
Tema.ancho = {
    hud = 300, -- tarjeta lateral del HUD
    dialogo = 460, -- tarjetas centrales (inicio, menú, resultado)
    ayuda = 620, -- cómo jugar y créditos
}

-- Orden de dibujo de las ScreenGui (más alto encima).
Tema.orden = {
    hud = 1,
    cabina = 2,
    avisos = 5,
    dialogo = 8,
    pruebas = 9,
    inicio = 10,
}

local GRIS = Color3.fromRGB(150, 150, 150)

-- Color de acento de una línea, desde DatosRed (nunca escrito a mano).
function Tema.acento(linea: string?): Color3
    local l = linea and (DatosRed.Lineas :: any)[linea]
    if l and type(l.color_hex) == "string" then
        return Color3.fromHex(l.color_hex)
    end
    return GRIS
end

-- Escala de la interfaz según el área segura (pt): 1 en celular y tableta, hasta 1.5 en pantallas
-- grandes de PC para que el HUD no se vea diminuto a 1080p o más.
function Tema.escalaPantalla(ancho: number, alto: number): number
    return math.clamp(math.min(ancho / 1280, alto / 720), 1, 1.5)
end

-- Texto claro u oscuro según el fondo (contraste).
function Tema.textoSobre(fondo: Color3): Color3
    local luz = 0.2126 * fondo.R + 0.7152 * fondo.G + 0.0722 * fondo.B
    return if luz > 0.55 then Color3.fromRGB(20, 20, 24) else Tema.color.texto
end

return Tema
