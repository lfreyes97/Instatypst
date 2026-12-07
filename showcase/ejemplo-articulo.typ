// Plantilla editorial (showcase/articulo). Compilar: typst compile --root . --font-path Fonts showcase/ejemplo-articulo.typ
#import "/showcase/articulo/articulo.typ": articulo, primer-parrafo

#show: articulo.with(
  titulo: "Los tiempos hipermodernos",
  categoria: "Ensayo",
  autor: "Sébastien Charles",
  fecha: "2026",
  theme: "sheet",
  accent: "tw4-orange-700",
  fonts: "editorial-classic",
)

#primer-parrafo[Este optimismo, que caracteriza precisamente a la filosofía de las Luces y al cientificismo del siglo XIX, carece ya de actualidad. Después de las catástrofes de que ha sido testigo el siglo XX, la razón ha perdido su dimensión positiva y se ataca en tanto que instrumento de dominio responsable y burocrático.]

Nuestra relación con los tiempos, y concretamente con el futuro, está ya marcada por esta crítica, aun cuando perduren, en el fondo, restos del pasado optimismo, sobre todo en el plano tecnocientífico.

== Un presente sin anclas

Desacreditados el pasado y el futuro, se tiende a pensar que el presente es la referencia esencial de los individuos democráticos, puesto que éstos han roto definitivamente con las tradiciones que barrió la modernidad y están de vuelta de esos mañanas que apenas se han ensalzado.
