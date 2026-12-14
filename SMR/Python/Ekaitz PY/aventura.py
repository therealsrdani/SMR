# ------------------------------------ #
### AVENTURA EN EL BOSQUE DE ARRIAGA ###
# ------------------------------------ #

# Inventario del jugador (lista)
inventario = [
    "poción","antorcha","bombas","pistola","tanques","granadas","extintores","mangueras","palo","c4","revólver","rifle","fusil",
    # TODO: Añade al menos 2 objetos iniciales como strings (ej: "poción", "antorcha")
]

# Estadísticas del jugador (diccionario)
jugador = {
    "nombre": "Héroe o heroína de Arriaga",
    "vida": 100,
    "ataque": 12,
    "defensa": 5,
    "contrataque": 20,
    "contradefensa": 98,
    # TODO: Añade una nueva estadística (por ejemplo: "defensa": 5)
}

# Lista de enemigos disponibles. Cada enemigo es un diccionario
enemigos = [
    {
        "nombre": "Raimon",
        "vida": 100,
        "ataque": 20
    },
    {
        "nombre": "Ugaitz",
        "vida": 1,
        "ataque": 30
    },
    {
        "nombre": "Mario Ernesto Calixto",
        "vida": 10,
        "ataque": 5
    }
    # TODO: Añade al menos 2 enemigos como diccionarios con "nombre", "vida" y "ataque"
]


def mostrar_inventario():
    print("Inventario actual:")
    # TODO: Recorre la lista inventario e imprímela una línea por objeto: prueba a usar enumerate
    for numero, objeto in enumerate(inventario):
        print(f"{numero +1 }, {objeto}")
    print("--------------------------------")


def explorar_bosque():
    print("Exploras el bosque y encuentras un objeto misterioso...")
    nuevo_objeto = "gema brillante"

    # TODO: Añade el nuevo objeto al inventario usando un método de lista

    print(f"Has obtenido: {nuevo_objeto}")


def elegir_enemigo():
    print("Te encuentras con un enemigo...")
    # TODO: Devuelve el primer enemigo de la lista y quítalo de la lista usando pop()
    # Pista: enemigo = enemigos.pop(??)
    enemigo = enemigos.pop(1)
    return enemigo


def combatir(enemigo):
    print(f"¡Combate contra {enemigo['nombre']}!")

    # TODO: Resta al enemigo la vida igual al ataque del jugador
    # enemigo["vida"] -= ???

    print(f"La vida del enemigo ahora es: {enemigo['vida']}")

# ----------------------------------------------------------------------
def main():
    print("=== AVENTURA EN EL BOSQUE DE ARRIAGA ===")

    mostrar_inventario()
    explorar_bosque()
    mostrar_inventario()

    enemigo = elegir_enemigo()
    print(f"{enemigo['nombre']} con {enemigo['vida']}.")
    print(f"¡Aparece un {enemigo['nombre']} con {enemigo['vida']} puntos de vida!")
    combatir(enemigo)

    print("Fin de la aventura. Ahora despierta y prepárate para el tercer reto")

# Ejecutar el juego
main()