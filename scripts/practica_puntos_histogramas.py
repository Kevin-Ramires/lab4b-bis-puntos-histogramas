# practica_puntos_histogramas.py — Práctica guiada 4b-bis (Python)
# Completa los pasos marcados con TODO. Ejecuta desde la raíz del repositorio:
#   python scripts/practica_puntos_histogramas.py
#
# Requiere: pandas, numpy, matplotlib.
#
# Reglas del buen gráfico que debes aplicar:
#   - un punto por observación (día de una tienda), no promedios;
#   - jitter pequeño y reproducible para evitar superposición;
#   - título que diga qué se muestra y ejes con unidades;
#   - histogramas comparables: mismos límites y misma escala;
#   - bins elegidos con criterio y justificados con los conteos;
#   - gráficos guardados como archivo en figuras/.

from pathlib import Path

import matplotlib

matplotlib.use("Agg")  # permite ejecutar sin pantalla

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from matplotlib.lines import Line2D

AZUL, ORO = "#205080", "#8a6d1f"
SALIDA = Path("figuras")
SALIDA.mkdir(exist_ok=True)


def guardar(fig, nombre):
    """Guarda la figura como PNG y libera la memoria."""
    fig.tight_layout()
    fig.savefig(SALIDA / f"{nombre}.png", dpi=150, bbox_inches="tight", facecolor="white")
    plt.close(fig)


def main():
        # TODO 1: carga y verificación de los datos
    ventas = pd.read_csv("data/ventas_express.csv")
    print("Forma:", ventas.shape)
    print(ventas.head())
    print(ventas.dtypes)
    print("Faltantes por columna:")
    print(ventas.isna().sum())
    print("Registros por tienda:")
    print(ventas["tienda"].value_counts())
    print("Registros por tipo de día:")
    print(ventas["tipo_dia"].value_counts())

    # TODO 2: tablas resumen por tienda y por tipo de día
    resumen_tienda = (
        ventas.groupby("tienda")["ventas"]
        .agg(["count", "mean", "median", "std", "min", "max"])
        .sort_values("median", ascending=False)
    )
    resumen_tipo = (
        ventas.groupby("tipo_dia")["ventas"]
        .agg(["count", "mean", "median", "std", "min", "max"])
        .reindex(["Laborable", "Fin de semana"])
    )
    resumen_todos = ventas["ventas"].agg(
        ["count", "mean", "median", "std", "min", "max"]
    )
    print("\nResumen por tienda (ordenado por mediana):")
    print(resumen_tienda.round(2))
    print("\nResumen por tipo de día:")
    print(resumen_tipo.round(2))
    print("\nResumen general:")
    print(resumen_todos.round(2))

    # ------------------------------------------------------------------
    # TODO 3: gráfico de puntos por tienda
    orden = resumen_tienda.index.tolist()
    posicion = {tienda: i for i, tienda in enumerate(orden)}
    rng = np.random.default_rng(7)
    jitter = rng.uniform(-0.16, 0.16, size=len(ventas))
    x = ventas["tienda"].map(posicion).to_numpy() + jitter

    fig, ax = plt.subplots(figsize=(7, 4.2))
    ax.scatter(
        x,
        ventas["ventas"],
        color=AZUL,
        alpha=0.65,
        s=28,
        edgecolors="white",
        linewidths=0.4,
    )
    for i, tienda in enumerate(orden):
        ax.hlines(
            resumen_tienda.loc[tienda, "median"],
            i - 0.32,
            i + 0.32,
            color=ORO,
            linewidth=2.5,
            label="Mediana por tienda" if i == 0 else None,
        )
    ax.set_xticks(range(len(orden)), orden)
    ax.set_ylim(0, 4000)
    ax.set_title("Ventas diarias por tienda: un punto por día")
    ax.set_xlabel("Tienda")
    ax.set_ylabel("Ventas diarias (USD)")
    ax.grid(axis="y", alpha=0.25)
    ax.legend()
    guardar(fig, "puntos_ventas_tienda")

    # TODO 4: los mismos puntos, coloreados por tipo de día
    colores = {"Laborable": AZUL, "Fin de semana": ORO}
    fig, ax = plt.subplots(figsize=(7, 4.2))
    for tipo, color in colores.items():
        mascara = (ventas["tipo_dia"] == tipo).to_numpy()
        ax.scatter(
            x[mascara],
            ventas.loc[mascara, "ventas"],
            color=color,
            alpha=0.65,
            s=28,
            edgecolors="white",
            linewidths=0.4,
            label=tipo,
        )
    ax.set_xticks(range(len(orden)), orden)
    ax.set_ylim(0, 4000)
    ax.set_title("Ventas diarias por tienda y tipo de día")
    ax.set_xlabel("Tienda")
    ax.set_ylabel("Ventas diarias (USD)")
    ax.grid(axis="y", alpha=0.25)
    ax.legend(title="Tipo de día")
    guardar(fig, "puntos_ventas_tipo_dia")
    # ------------------------------------------------------------------

    # ------------------------------------------------------------------
    # TODO 5: histogramas de 10 y 40 intervalos, mismos límites
    limites = (ventas["ventas"].min(), ventas["ventas"].max())
    for bins in (10, 40):
        fig, ax = plt.subplots(figsize=(7, 4.2))
        ax.hist(
            ventas["ventas"],
            bins=bins,
            range=limites,
            color=AZUL,
            edgecolor="white",
        )
        ax.set_xlim(0, 4000)
        ax.set_title(f"Distribución de ventas diarias ({bins} intervalos)")
        ax.set_xlabel("Ventas diarias (USD)")
        ax.set_ylabel("Días")
        ax.grid(axis="y", alpha=0.25)
        guardar(fig, f"hist_bins{bins}")

    # TODO 6: histograma elegido (20 intervalos) con media y mediana
    media = ventas["ventas"].mean()
    mediana = ventas["ventas"].median()
    fig, ax = plt.subplots(figsize=(7, 4.2))
    ax.hist(
        ventas["ventas"],
        bins=20,
        range=limites,
        color=AZUL,
        edgecolor="white",
    )
    ax.axvline(
        media,
        color=ORO,
        linewidth=2,
        label=f"Media: {media:.1f} USD",
    )
    ax.axvline(
        mediana,
        color="black",
        linestyle="--",
        linewidth=2,
        label=f"Mediana: {mediana:.1f} USD",
    )
    ax.set_xlim(0, 4000)
    ax.set_title("Distribución de ventas diarias (20 intervalos)")
    ax.set_xlabel("Ventas diarias (USD)")
    ax.set_ylabel("Días")
    ax.grid(axis="y", alpha=0.25)
    ax.legend()
    guardar(fig, "hist_bins20")
    # ------------------------------------------------------------------

    # ------------------------------------------------------------------
    # TODO 7: histograma por tipo de día, dos paneles comparables
    fig, axes = plt.subplots(
        1, 2, sharex=True, sharey=True, figsize=(9.2, 4)
    )
    for ax, (tipo, color) in zip(axes, colores.items()):
        datos = ventas.loc[ventas["tipo_dia"] == tipo, "ventas"]
        ax.hist(datos, bins=20, range=limites, color=color, edgecolor="white")
        ax.axvline(
            datos.median(),
            color="black",
            linestyle="--",
            linewidth=1.8,
            label=f"Mediana: {datos.median():.1f} USD",
        )
        ax.set_title(tipo)
        ax.set_xlabel("Ventas diarias (USD)")
        ax.set_xlim(0, 4000)
        ax.grid(axis="y", alpha=0.25)
        ax.legend()
    axes[0].set_ylabel("Días")
    fig.suptitle("Ventas diarias por tipo de día (20 intervalos)")
    guardar(fig, "hist_por_tipo_dia")

    # TODO 8: verificación final de bins, extremos y figuras
    for bins in (10, 20, 40):
        conteos, bordes = np.histogram(
            ventas["ventas"], bins=bins, range=limites
        )
        print(
            f"\nBins {bins}: ancho {bordes[1] - bordes[0]:.1f} USD, "
            f"vacíos {(conteos == 0).sum()}"
        )
        print("Conteos:", conteos.tolist())

    columnas = ["fecha", "dia_semana", "tienda", "tipo_dia", "ventas"]
    print("\nTres ventas más bajas:")
    print(ventas.nsmallest(3, "ventas")[columnas].to_string(index=False))
    print("\nTres ventas más altas:")
    print(ventas.nlargest(3, "ventas")[columnas].to_string(index=False))
    print("\nLaborable más alto:")
    print(
        ventas[ventas["tipo_dia"] == "Laborable"]
        .nlargest(1, "ventas")[columnas]
        .to_string(index=False)
    )

    figuras = sorted(p.name for p in SALIDA.glob("*.png"))
    print(f"\nFiguras generadas ({len(figuras)}):", figuras)
    # ------------------------------------------------------------------

    print(f"Listo: revisa los gráficos en {SALIDA}/")


if __name__ == "__main__":
    main()
