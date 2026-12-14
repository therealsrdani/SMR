# LISTAKO ELEMENTUAK PANTAILAN ERAKUTSI

ikasleak=["Haritz", "Oier", "Mikel", "Xabi", "Eneko", "Hamza", "Ane", "Dani", "Eva", "Marco", "Daniel", "Ekaitz", "Asier", "Nico"]

for ik in ikasleak:
    print(ik)

ind = 0
while ind < len(ikasleak):
    print(ikasleak[ind])
    ind += 1


# HIZTEGIA SORTUKO DUGU

ikasle={
    'izena': 'Ekaitz',
    'abizena': 'Perez',
    'adina': 20,
}


# HIZTEGIAREN DATUAK ERAKUTSIKO DITUGU PANTAILAN

print(f"ikaslearen izena: {ikasle['izena']}")
print(f"ikaslearen abizena: {ikasle['abizena']}")
print(f"ikaslearen adina: {ikasle['adina']}")


# HIZTEGIAK DITUEN LISTA BAT SORTUKO DUGU

ikasleak=[
    {'izena': 'Ekaitz', 'abizena': 'Perez', 'adina': 20},
    {'izena': 'Haritz', 'abizena': 'Arrieta', 'adina': 35},
    {'izena': 'Oier', 'abizena': 'Gonzalez', 'adina': 25}
]

print(ikasleak[len(ikasleak)-1])


# LISTAKO ELEMENTUAK PANTAILAN ERAKUTSIKO DITUGU

for i in ikasleak:
    print(f"ikaslearen izena: {i['izena']}")
    print(f"ikaslearen abizena: {i['abizena']}")
    print(f"ikaslearen adina: {i['adina']}")