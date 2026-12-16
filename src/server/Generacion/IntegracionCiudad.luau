--!strict
-- Integración de la ciudad de mallas de la Fase 11 en la escena (fase-12 §3.1 y §3.2).
--
-- La sesión de Studio importa los paquetes .glb (tools/ciudad/paquetes.py) con el Importador 3D
-- y guarda los modelos como .rbxm en assets/roblox/ciudad/, que Rojo pone en
-- ServerStorage.CiudadImportada. Aquí, por cada malla de DatosCiudadMallas:
-- - se busca la MeshPart por nombre (<bloque>__<material>_<k>), se clona y se coloca con su
--   centro y tamaño del manifiesto (no importa dónde ni a qué escala la insertó el importador);
-- - decorado sin física: CanCollide, CanQuery y CanTouch en false; CastShadow en false;
-- - un Model por bloque (`Mallas_<bloque>`) con streaming atómico; el horizonte en un Model
--   persistente (y SLIM si Config.HorizonteSLIM; vista-ciudad §6.3);
-- - donde un corredor quedó completo, se retiran las cajas grises que reemplaza (edificios y
--   calzadas); los puentes grises quedan invisibles para conservar su colisión.
-- Un corredor con mallas faltantes no se integra (mejor la ciudad gris completa que con huecos).
-- Contrato: aplicar(escena, F, hipotesis, fuente?) -> Resultado. No toca servicios salvo
-- ServerStorage para hallar la fuente por defecto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Compartido = ReplicatedStorage.Compartido
local CiudadMallas = require(Compartido.CiudadMallas)
local Config = require(Compartido.Config)

local IntegracionCiudad = {}

export type Resultado = {
    aplica: boolean,
    corredores: { [string]: { estado: string, colocadas: number, faltan: number } },
    retiradas: number,
}

local MARGEN_COBERTURA = 8 -- studs alrededor de cada bloque de mallas

local function indice(fuente: Instance): { [string]: BasePart }
    local r: { [string]: BasePart } = {}
    for _, x in fuente:GetDescendants() do
        if x:IsA("BasePart") and not r[x.Name] then
            r[x.Name] = x
        end
    end
    return r
end

local function preparar(p: BasePart, m: CiudadMallas.Malla)
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Color = m.color
    p.Size = m.tamano
    p.PivotOffset = CFrame.identity
    p.CFrame = CFrame.new(m.centro)
    if p:IsA("MeshPart") then
        p.TextureID = "" -- el color sale del manifiesto, no de la textura del importador
    end
    for _, h in p:GetChildren() do
        if h:IsA("SurfaceAppearance") or h:IsA("Decal") then
            h:Destroy()
        end
    end
    p:SetAttribute("Material", m.material)
end

local function retirarGris(escena: Instance, bloques: { CiudadMallas.Bloque }): number
    local ciudad = escena:FindFirstChild("Ciudad")
    if not ciudad then
        return 0
    end
    local n = 0
    for _, bloque in ciudad:GetChildren() do
        local edificios = string.match(bloque.Name, "^Ciudad_") or string.match(bloque.Name, "^CiudadMedia_")
        if edificios or bloque.Name == "Vialidades" then
            for _, p in bloque:GetChildren() do
                if p:IsA("BasePart") and CiudadMallas.cubre(bloques, p.CFrame.Position, MARGEN_COBERTURA) then
                    if p.Name == "Edificio" or p.Name == "Calzada" then
                        p:Destroy()
                        n += 1
                    elseif p.Name == "Puente" or p.Name == "ColumnaPuente" or p.Name == "RampaPuente" then
                        p.Transparency = 1
                        n += 1
                    end
                end
            end
            if #bloque:GetChildren() == 0 then
                bloque:Destroy()
            end
        end
    end
    return n
end

local function fuentePorDefecto(): Instance?
    local ok, ss = pcall(function()
        return game:GetService("ServerStorage")
    end)
    return if ok and ss then ss:FindFirstChild("CiudadImportada") else nil
end

-- corredores: los que integra esta escena (por defecto LA, L9 y el horizonte, que es uno solo
-- para toda la red; la escena de Jamaica pide solo {"JAM"}).
function IntegracionCiudad.aplicar(
    escena: Instance,
    F: number,
    hipotesis: string,
    fuente: Instance?,
    corredores: { string }?
): Resultado
    local resultado: Resultado = { aplica = false, corredores = {}, retiradas = 0 }
    local origen = fuente or fuentePorDefecto()
    if not CiudadMallas.aplica(F, hipotesis) or not origen then
        return resultado
    end
    local partes = indice(origen)
    if next(partes) == nil then
        return resultado
    end
    resultado.aplica = true
    local raiz = Instance.new("Model")
    raiz.Name = "CiudadMallas"
    local cubiertos: { CiudadMallas.Bloque } = {}

    local lista: { string } = corredores or { "LA", "L9", "horizonte" }
    for _, corredor in lista do
        local mallas = CiudadMallas.mallas(corredor)
        local faltan = 0
        for _, m in mallas do
            if not partes[m.nombre] then
                faltan += 1
            end
        end
        if faltan > 0 then
            resultado.corredores[corredor] = {
                estado = if faltan == #mallas then "sin importar" else "incompleto",
                colocadas = 0,
                faltan = faltan,
            }
            continue
        end
        local contenedor = Instance.new("Model")
        contenedor.Name = if corredor == "horizonte" then "Horizonte" else "Corredor_" .. corredor
        if corredor == "horizonte" then
            contenedor.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
            if Config.v.HorizonteSLIM then
                -- SLIM sigue en beta de cliente (2026); si la propiedad o el valor no existen, queda
                -- Persistent (vista-ciudad §6.3, alternativa 2).
                pcall(function()
                    (contenedor :: any).LevelOfDetail = (Enum :: any).ModelLevelOfDetail.SLIM
                end)
            end
        end
        local modelos: { [string]: Model } = {}
        for _, m in mallas do
            local modelo: Model? = modelos[m.bloque]
            if not modelo then
                local nuevo = Instance.new("Model")
                nuevo.Name = "Mallas_" .. m.bloque
                if corredor ~= "horizonte" then
                    nuevo.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
                end
                nuevo:SetAttribute("Capa", m.capa)
                nuevo.Parent = contenedor
                modelos[m.bloque] = nuevo
                modelo = nuevo
            end
            local p = partes[m.nombre]:Clone()
            preparar(p, m)
            p.Parent = modelo
        end
        contenedor.Parent = raiz
        resultado.corredores[corredor] = { estado = "completo", colocadas = #mallas, faltan = 0 }
        if corredor ~= "horizonte" then
            for _, b in CiudadMallas.bloques(corredor) do
                table.insert(cubiertos, b)
            end
        end
    end

    resultado.retiradas = retirarGris(escena, cubiertos)
    for corredor, r in resultado.corredores do
        raiz:SetAttribute("Estado_" .. corredor, r.estado)
    end
    raiz:SetAttribute("CajasRetiradas", resultado.retiradas)
    raiz.Parent = escena
    return resultado
end

return IntegracionCiudad
