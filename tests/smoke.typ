// Prueba mínima: el paquete se importa y compila.
#import "../src/lib.typ": version

#assert(version == "0.2.0", message: "versión inesperada")

#text(size: 20pt)[Instatypst v2 · #version]
