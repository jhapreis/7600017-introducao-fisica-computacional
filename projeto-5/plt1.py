import numpy as np
from typing import Self
from dataclasses import dataclass
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation, PillowWriter


@dataclass
class DataFile:
    tau: np.ndarray[np.float64]
    rho: np.ndarray[np.float64]
    rhox: np.ndarray[np.float64]
    rhoy: np.ndarray[np.float64]
    v: np.ndarray[np.float64]
    vx: np.ndarray[np.float64]
    vy: np.ndarray[np.float64]

    @classmethod
    def from_file(cls, file: str) -> Self:
        dados = np.loadtxt(file)
        return cls(
            **{
                "tau": dados[:, 0],
                "rho": dados[:, 1],
                "rhox": dados[:, 2],
                "rhoy": dados[:, 3],
                "v": dados[:, 4],
                "vx": dados[:, 5],
                "vy": dados[:, 6],
            }
        )

    @property
    def size(self) -> int:
        return self.tau.size


plt.style.use("seaborn-v0_8-whitegrid")
plt.rcParams.update(
    {
        "font.size": 11,
        "axes.labelsize": 12,
        "axes.titlesize": 13,
        "xtick.labelsize": 10,
        "ytick.labelsize": 10,
        "legend.fontsize": 10,
        "figure.autolayout": True,
    }
)


def orbitas_circulares() -> None:
    d = DataFile.from_file(file="tarefa-1a-orbitas-circulares-terra.dat")

    fig, ax = plt.subplots(figsize=(8, 5))

    ax.set_title(r"Tarefa 1a: Movimento Circular dos Planetas")
    ax.set_xlabel("Posição $x$")
    ax.set_ylabel("Posição $y$")
    # ax.set_aspect("equal", adjustable="box")
    ax.legend(loc="upper right")
    ax.grid(True, linestyle=":", alpha=0.6)

    ax.plot(
        d.rhox,
        d.rhoy,
        color="gray",
        linestyle="--",
        linewidth=1,
        alpha=0.5,
        label="Trajetória do movimento circular"
    )

    (linha_animada,) = ax.plot([], [], color="tab:blue", lw=2.5)
    (ponto_atual,) = ax.plot([], [], "o", color="tab:red", markersize=7)

    def atualizar(frame: int):
        linha_animada.set_data(d.rhox[: frame + 1], d.rhoy[: frame + 1])
        ponto_atual.set_data([d.rhox[frame]], [d.rhoy[frame]])
        return linha_animada, ponto_atual

    animacao = FuncAnimation(fig, atualizar, frames=d.size, interval=100, blit=True)

    animacao.save(
        filename="grafico_tarefa1a_orbitas_circulares.gif",
        writer=PillowWriter(fps=10),
    )
    plt.close(fig)

    print("-> Salvo: grafico_tarefa1a_orbitas_circulares.png")


if __name__ == "__main__":
    orbitas_circulares()
