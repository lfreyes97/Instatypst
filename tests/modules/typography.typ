// typography: la integridad del registro de fuentes (tokens), las parejas, la resolución de fuentes y la escala.
// No compila fuentes: comprueba datos. La cobertura real de griego y hebreo la mide scripts/auditar-fuentes.py.
#import "/src/modules/typography/font-tokens.typ": tokens, token, family, by-category, by-script
#import "/src/modules/typography/font-pairings.typ": library as pairings
#import "/src/modules/typography/fonts.typ": resolve-fonts, resolve-font, font-roles
#import "/src/modules/typography/typography.typ": step-size, step-aliases, merge-style, style-size, role-defaults, text-roles, style-keys, typeset, scale-base, scale-ratio

#let categories = ("display", "body", "mono", "hand", "ornament")
#let valid-scripts = ("latin", "greek", "hebrew")

// ── tokens ──
#for (k, t) in tokens {
  let w = "tokens." + k
  assert(type(t.family) == str and t.family != "", message: w + ": familia vacía")
  assert(t.category in categories, message: w + ": categoría desconocida " + repr(t.category))
  assert(type(t.variable) == bool, message: w + ": `variable` es un booleano")
  if "axes" in t {
    assert(t.variable, message: w + ": declara ejes pero `variable` es false")
    for (a, r) in t.axes {
      assert(r.len() == 2 and r.at(0) <= r.at(1), message: w + ": el eje " + a + " debe ser (mín, máx)")
    }
  }
  if "scripts" in t {
    assert(t.scripts.all(s => s in valid-scripts), message: w + ": `scripts` solo admite " + valid-scripts.join(", "))
    assert("latin" in t.scripts, message: w + ": una fuente que declara `scripts` también debe tener latín")
  }
}
#assert(tokens.values().map(t => t.family).dedup().len() == tokens.len(), message: "tokens: dos tokens con la misma familia")

// ── parejas ──
#for (name, p) in pairings {
  for (role, key) in p {
    assert(role in font-roles, message: "pareja " + name + ": rol desconocido " + repr(role))
    assert(key in tokens, message: "pareja " + name + ": el token " + repr(key) + " no existe")
  }
  assert("display" in p and "body" in p, message: "pareja " + name + ": falta display o body")
  let r = resolve-fonts(name, name)
  assert(r.keys().all(k => type(r.at(k)) == str), message: "pareja " + name + ": una familia resuelta no es texto")
  assert("annotation" in r and "main" in r and r.main == r.body, message: "pareja " + name + ": annotation y main siempre existen")
  // el griego y el hebreo siempre existen: el rol de la pareja o, si no lo da, el body
  assert("greek" in r and "hebrew" in r, message: "pareja " + name + ": greek y hebrew siempre existen")
  assert(r.greek == (if "greek" in p { family(p.greek) } else { r.body }), message: "pareja " + name + ": greek es su rol o el body")
  assert(r.hebrew == (if "hebrew" in p { family(p.hebrew) } else { r.body }), message: "pareja " + name + ": hebrew es su rol o el body")
  // un rol por escritura debe apuntar a una fuente que declara esa escritura
  for (role, script) in (greek: "greek", hebrew: "hebrew") {
    if role in p { assert(script in token(p.at(role)).at("scripts", default: ()), message: "pareja " + name + ": " + role + " apunta a " + p.at(role) + ", que no declara " + script) }
  }
}

// ── resolve-fonts ──
#let base = resolve-fonts(auto, "swiss")
#assert(base.display == family("bebas-neue"), message: "swiss: display es Bebas Neue")
#let over = resolve-fonts((body: "Inter"), "swiss")
#assert(over.body == "Inter" and over.main == "Inter" and over.display == base.display, message: "fonts: una familia suelta sustituye el body")
#assert(resolve-fonts("scholarly", "swiss").body == family("gentium-book-plus"), message: "fonts: una pareja por nombre")
#assert(resolve-font("display", base) == base.display and resolve-font("eb-garamond", base) == family("eb-garamond"), message: "resolve-font: rol y token")

#assert(resolve-fonts("scholarly", "swiss").hebrew == family("noto-serif-hebrew"), message: "scholarly: el hebreo lo pone Noto Serif Hebrew")
#assert(resolve-fonts((hebrew: "Cardo"), "swiss").hebrew == "Cardo" and resolve-fonts((greek: "GFS Didot"), "swiss").greek == "GFS Didot", message: "fonts: greek y hebrew se pueden dar sueltos")

// ── griego y hebreo declarados ──
#assert("gfs-didot" in by-script("greek") and "gentium-book-plus" in by-script("greek"), message: "by-script: griego")
#assert("noto-serif-hebrew" in by-script("hebrew") and "cardo" in by-script("hebrew"), message: "by-script: hebreo")
#assert("gentium-book-plus" not in by-script("hebrew") and "noto-serif-hebrew" not in by-script("greek"), message: "by-script: las que NO cubren una escritura no la declaran")
#assert(by-category("mono").len() > 0 and by-category("display").len() > 0, message: "by-category")
// la pareja pensada para texto con griego: display y body lo cubren
#assert(("display", "body", "annotation").all(r => "greek" in token(pairings.scholarly.at(r)).scripts), message: "scholarly: display, body y annotation cubren griego")

// ── escala y estilos ──
#assert(step-size(0) == scale-base and step-size(2) == scale-base * calc.pow(scale-ratio, 2), message: "escala: pasos")
#assert(step-size("reading") == step-size(step-aliases.reading), message: "escala: los alias son pasos")
#assert(text-roles.all(r => r in role-defaults), message: "role-defaults: cada rol de text-roles tiene valores por defecto")
#for (r, s) in role-defaults {
  assert(r in text-roles, message: "role-defaults: el rol " + r + " no está en text-roles")
  assert(s.keys().all(k => k in style-keys), message: "role-defaults." + r + ": clave de estilo desconocida")
}
#assert("size" not in merge-style((size: 20), (step: 3)) and merge-style((size: 20), (step: 3)).step == 3, message: "merge-style: un step anula el size")
#assert(style-size((size: 22)) == 22 and style-size((step: 0)) == scale-base, message: "style-size")

// ── typeset ──
#let ctx = (unit: 1pt, colors: (ink: black, quiet: gray), fonts: base)
#assert(type(typeset(role-defaults.prose, [Soli Deo gloria], ctx)) == content, message: "typeset: devuelve contenido")

// ── API pública: `typography.family` y `typography.resolve-font` (para presets fuera del paquete) ──
#import "/src/lib.typ": typography as _pub
#assert(_pub.family("inter") == family("inter"), message: "typography.family: el módulo público lo exporta")
#assert(_pub.resolve-font("inter", (:)) == resolve-font("inter", (:)), message: "typography.resolve-font: el módulo público lo exporta")
