#!/usr/bin/env python3
"""Llena el ADN visual de las estaciones de la rebanada de prueba.

Uso: python3 scripts/llenar_adn_rebanada.py
Se ejecuta DESPUÉS de construir_base.py (que regenera estaciones.csv/json
con el ADN en null). Este script reaplica el ADN de la rebanada para que
regenerar la base no lo pierda. Solo toca los 6 registros de la rebanada.

Fuentes consultadas el 2026-12-14. Los hex de paleta son estimaciones
visuales desde fotografía, no mediciones oficiales. Lo no verificado
queda marcado provisional en el texto del campo y en estado_adn.
Sin datos de Google Maps/Street View.
"""
import csv
import json
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent

ADN = {
    "LA-01": {
        "tipo_anden": "terminal subterránea, dos andenes laterales y dos vías centrales",
        "paleta_muros": "aplanado claro #D8D2C4 (estimado, provisional); señalización morada de línea #981D97; piso de mármol gris #6E6A63/#9A968E (estimado)",
        "materiales": "concreto con aplanado, trabes preesforzadas vistas, muretes y barandales; piso de mármol pulido (familia Línea A)",
        "cubierta": "nave subterránea con techo-lucernario central y puente central sobre los andenes; andén porticado con muros retranqueados",
        "arte_rasgos": "andén porticado con luz cenital ritmada por intercolumnios; icono: dos banderas. Sin mural verificado en el andén de Línea A (la Alegoría de Elías Jáuregui está en el acceso de Línea 5)",
        "referencias_foto": "https://inperfecto.com.mx/2019/10/20/ciudad-en-movimiento-la-linea-a/ (descripción arquitectónica de la terminal, puente central y lucernario); https://es.wikipedia.org/wiki/Pantitlán_(estación) (CC BY-SA; única subterránea de la Línea A, icono dos banderas); https://es.wikipedia.org/wiki/Línea_A_del_Metro_de_la_Ciudad_de_M%C3%A9xico (CC BY-SA; terminales de la línea con dos andenes laterales y dos vías centrales)",
        "estado_adn": "parcial_rebanada",
    },
    "LA-02": {
        "tipo_anden": "central (isla), un andén y dos vías",
        "paleta_muros": "concreto visto #8A857C; cerámica esmaltada azul oscuro #1F3A6E en muros bajos; columnas tubo rojo vivo #B3271E; cubierta oscura #2E2A26; señalización morada #981D97; puentes de acceso amarillos #E3B505; piso damero gris #7A7A7A/#B5B5B0 (hex estimados desde foto)",
        "materiales": "muros de concreto con cerámica azul, columnata de tubos metálicos rojos, mezzanine sobre trabeación metálica y losacero vistas, piso de mármol pulido en damero gris, bancas de concreto",
        "cubierta": "bóveda de cañón corrido metálica autosoportante sobre el andén, abierta por los costados; luminarias cilíndricas colgantes en pares",
        "arte_rasgos": "icono: dos espigas de trigo; estela y letreros morados con nombre; sin mural verificado",
        "referencias_foto": "https://commons.wikimedia.org/wiki/File:MetroAgricolaOrientalPlatform.JPG (dominio público, 2008; andén central, columnas rojas, cerámica azul, bóveda); https://commons.wikimedia.org/wiki/File:Metro_Agricola_Oriental_04.JPG (CC BY-SA 3.0, 2013; acceso amarillo, estela con icono de espigas); https://inperfecto.com.mx/2019/10/20/ciudad-en-movimiento-la-linea-a/ (estaciones intermedias prototipo: cerámica azul, tubos rojos, bóveda de cañón, puentes amarillos); https://es.wikipedia.org/wiki/Agr%C3%ADcola_Oriental_(estaci%C3%B3n) (CC BY-SA; 1 andén, 2 vías, icono)",
        "estado_adn": "completo_rebanada",
    },
    "LA-03": {
        "tipo_anden": "central (isla), un andén y dos vías",
        "paleta_muros": "concreto visto #8A857C; cerámica esmaltada azul oscuro #1F3A6E en muros bajos; columnas tubo rojo vivo #B3271E; cubierta oscura #2E2A26; señalización morada #981D97; puente vehicular amarillo del Periférico visible al fondo #E3B505; piso damero gris #7A7A7A/#B5B5B0 (hex estimados desde foto)",
        "materiales": "muros de concreto con cerámica azul, columnata de tubos metálicos rojos, mezzanine sobre trabeación metálica, piso de mármol pulido en damero gris",
        "cubierta": "bóveda de cañón corrido metálica autosoportante, abierta por los costados; luminarias cilíndricas colgantes en pares",
        "arte_rasgos": "icono: proa de canoa azteca sobre corriente de agua; rasgo exterior distintivo: puente elevado del Anillo Periférico (Av. Canal de San Juan) cruzando sobre la Calz. Ignacio Zaragoza junto a la estación; sin mural verificado",
        "referencias_foto": "https://commons.wikimedia.org/wiki/File:MetroCanalSanJuanPlatform.JPG (dominio público, 2008; andén central y familia Línea A); https://commons.wikimedia.org/wiki/File:Metro_Canal_de_San_Juan_(2026)_2.jpg (CC BY-SA 4.0, 2026; andén, bóveda y entorno con árboles y vialidad); https://es.wikipedia.org/wiki/Canal_de_San_Juan_(estaci%C3%B3n) (CC BY-SA; 1 andén, 2 vías, icono canoa); https://mexicocity.cdmx.gob.mx/venues/metro-canal-de-san-juan/ (Gobierno CDMX; puente del Periférico visible desde la estación)",
        "estado_adn": "completo_rebanada",
    },
    "L9-01": {
        "tipo_anden": "terminal elevada, dos andenes isla y tres vías",
        "paleta_muros": "paneles blancos/gris claro #E8E8E6/#9AA0A3; piso de mármol en damero gris oscuro #3A3A3C/#8B8B88; señalización café de línea #512F2E y amarilla de correspondencia #F2C500; guía podotáctil amarilla #E8C832 (hex estimados desde foto)",
        "materiales": "estructura de viaducto elevado de concreto, plafón metálico perforado, paneles claros en muros y muretes, piso de mármol restituido en rehabilitación 2023-2024, malla ciclónica en accesos",
        "cubierta": "cubierta plana de estación elevada con plafón metálico perforado y luminarias fluorescentes lineales; andenes abiertos a la vista de la ciudad por los costados",
        "arte_rasgos": "icono: dos banderas; placas/mosaicos conmemorativos de Isabel Tecuichpo y Cuauhtémoc en instalaciones de Línea 9; señalización grande de correspondencia a líneas A, 5 y 1; vista exterior a CETRAM y colonias bajas del oriente",
        "referencias_foto": "https://commons.wikimedia.org/wiki/File:Estaci%C3%B3n_Pantitl%C3%A1n_del_Metro_de_la_Ciudad_de_M%C3%A9xico_21.jpg (CC BY-SA 4.0, 2025; andenes Línea 9 y letrero de correspondencia); https://commons.wikimedia.org/wiki/File:Estaci%C3%B3n_Pantitl%C3%A1n_del_Metro_de_la_Ciudad_de_M%C3%A9xico_17.jpg (CC BY-SA 4.0, 2025; señalización y piso de mármol); https://commons.wikimedia.org/wiki/File:Mosaico_de_Isabel_Tecuichpo_en_la_estaci%C3%B3n_Pantitl%C3%A1n_del_Metro_de_la_Ciudad_de_M%C3%A9xico_03.jpg (CC BY-SA 4.0, 2025; placa conmemorativa); https://es.wikipedia.org/wiki/Pantitlán_(estación) (CC BY-SA; única terminal elevada de dos andenes y tres vías)",
        "estado_adn": "completo_rebanada",
    },
    "L7-08": {
        "tipo_anden": "laterales, dos andenes y dos vías, separados por muro/columna central con ventanas entre sentidos",
        "paleta_muros": "estado adoptado: remodelación reabierta 2026-05-18; granito/mármol negro #1C1C1E y gris #6F7276 en muros, piso y escaleras; celosía/vigas de madera en techo #8A5A33; señalización naranja de línea #E87722; vitrales multicolor en accesos (hex estimados desde prensa/foto)",
        "materiales": "túnel profundo (~28-30 m) de sección compuesta con columna central; acabados 2026 de granito gris y negro, plafones negros marmoleados, techo decorativo de vigas de madera, luz cálida, torniquetes automáticos de puertas abatibles",
        "cubierta": "bóveda de túnel profundo; en andén, techo renovado con estructura de apariencia de madera y luminarias lineales cálidas",
        "arte_rasgos": "icono: fachada lateral del antiguo Auditorio Nacional; mural conservado Urbanhistorias del rock mexicano / Un viaje por el rock and roll de Jorge Flores Manjarrez; murales nuevos 2026 con deidades prehispánicas junto a escaleras entre andenes; vitrales 2026 en accesos de Reforma con colibrí, mazorca, nopal y ajolote; señalización bilingüe español/inglés",
        "referencias_foto": "https://www.mexicodesconocido.com.mx/metro-auditorio-remodelacion.html (2026; granito gris/negro, vigas de madera, vitrales, reapertura 2026-05-18); https://www.elgrafico.mx/al-dia/2026/05/19/ya-abrieron-la-estacion-auditorio-de-la-linea-7-del-metro-cdmx-como-se-ve-despues-de-la-remodelacion/ (2026; plafones negros, murales, torniquetes); https://es.wikipedia.org/wiki/Auditorio_(estaci%C3%B3n_del_Metro_de_Ciudad_de_M%C3%A9xico) (CC BY-SA; túnel profundo, 2 andenes/2 vías, icono, mural de Flores Manjarrez, fechas de remodelación); https://commons.wikimedia.org/wiki/File:Metro_Auditorio_2025_14.jpg (CC BY-SA 4.0, 2025, estado previo a remodelación: túnel de acceso, concreto claro y piso de loseta rojiza; solo referencia de geometría)",
        "estado_adn": "completo_rebanada",
    },
    "L4-02": {
        "tipo_anden": "laterales, dos andenes y dos vías (familia elevada Línea 4; provisional sin foto directa del andén de Jamaica)",
        "paleta_muros": "provisional de familia Línea 4: paneles naranja #D96C1E en muros bajos del andén, banda de señalización cian #6BBBAE, concreto y estructura gris #9A9A96, cubierta translúcida clara #D9E2DE, piso gris #8E8E8A (hex estimados desde foto de estación hermana)",
        "materiales": "viaducto elevado de concreto sobre Av. Congreso de la Unión, estructura metálica de cubierta, paneles de cerramiento, piso de loseta gris; pasillo de correspondencia a Línea 9 con muros de mármol beige y piso de mármol gris",
        "cubierta": "cubierta elevada con franjas translúcidas/lucernarios que dejan entrar luz natural y luminarias fluorescentes (familia Línea 4, provisional)",
        "arte_rasgos": "icono: mazorca de maíz; escultura exterior abstracta gris con tubos rojos y base roja junto a la estación; entorno del Mercado de Jamaica (flores) hacia el sur por Línea 9; vitrinas culturales y cibercentro en correspondencia según STC; sin mural verificado en andén Línea 4",
        "referencias_foto": "https://commons.wikimedia.org/wiki/File:Metro_Jamaica_02.JPG (CC BY-SA 3.0, 2013; escultura exterior); https://commons.wikimedia.org/wiki/File:Transbordo_de_la_estaci%C3%B3n_Jamaica_del_Metro_de_la_Ciudad_de_M%C3%A9xico.jpg (CC BY-SA 4.0, 2025; pasillo de correspondencia, mármol beige/gris); https://commons.wikimedia.org/wiki/File:PlatformFrayServandoDF.JPG (dominio público; andén elevado familia Línea 4: laterales, paneles naranja, banda cian, lucernarios); https://www.metro.cdmx.gob.mx/la-red/linea-4/jamaica (STC oficial; icono mazorca, salidas, vitrinas y cibercentro)",
        "estado_adn": "parcial_rebanada",
    },
}

CAMPOS = ["tipo_anden", "paleta_muros", "materiales", "cubierta",
          "arte_rasgos", "referencias_foto", "estado_adn"]


def aplicar(registros):
    por_id = {r["id"]: r for r in registros}
    faltantes = [i for i in ADN if i not in por_id]
    if faltantes:
        raise SystemExit(f"ids no encontrados en la base: {faltantes}")
    for id_, campos in ADN.items():
        por_id[id_].update(campos)
    return registros


def main():
    ruta_json = BASE / "estaciones.json"
    registros = json.loads(ruta_json.read_text(encoding="utf-8"))
    aplicar(registros)
    ruta_json.write_text(json.dumps(registros, ensure_ascii=False, indent=2) + "\n",
                         encoding="utf-8")

    ruta_csv = BASE / "estaciones.csv"
    with open(ruta_csv, encoding="utf-8", newline="") as f:
        lector = csv.DictReader(f)
        campos_csv = lector.fieldnames
        filas = list(lector)
    aplicar(filas)
    with open(ruta_csv, "w", encoding="utf-8", newline="") as f:
        escritor = csv.DictWriter(f, fieldnames=campos_csv, lineterminator="\n")
        escritor.writeheader()
        for fila in filas:
            salida = {}
            for k in campos_csv:
                v = fila.get(k)
                if isinstance(v, list):
                    v = ";".join(v)
                salida[k] = "" if v is None else v
            escritor.writerow(salida)

    print(f"ADN aplicado a {len(ADN)} registros: {', '.join(sorted(ADN))}")


if __name__ == "__main__":
    main()
