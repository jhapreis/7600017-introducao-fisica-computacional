import numpy as np
from glob import glob
from typing import Self
import matplotlib.pyplot as plt
from dataclasses import dataclass

PLANETAS = [
    (
        "mercurio",
        "venus",
        "terra",
        "marte",
    ),
    (
        "jupiter",
        "saturno",
        "urano",
        "netuno",
    ),
]


@dataclass
class DataFileTrajetoria:
    tau: np.ndarray[np.float64]
    rho: np.ndarray[np.float64]
    rhox: np.ndarray[np.float64]
    rhoy: np.ndarray[np.float64]
    v: np.ndarray[np.float64]
    vx: np.ndarray[np.float64]
    vy: np.ndarray[np.float64]
    energy: np.ndarray[np.float64]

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
                "energy": dados[:, 7],
            }
        )

    @property
    def size(self) -> int:
        return self.tau.size


@dataclass
class DataFileDeltaTau:

    dtau: np.ndarray[np.float64]
    delta_mercurio: np.ndarray[np.float64]
    delta_venus: np.ndarray[np.float64]
    delta_terra: np.ndarray[np.float64]
    delta_marte: np.ndarray[np.float64]
    delta_jupiter: np.ndarray[np.float64]
    delta_saturno: np.ndarray[np.float64]
    delta_urano: np.ndarray[np.float64]
    delta_netuno: np.ndarray[np.float64]

    @classmethod
    def from_file(cls, file: str) -> Self:
        dados = np.loadtxt(file)
        return cls(
            **{
                "dtau": dados[:, 0],
                "delta_mercurio": dados[:, 1],
                "delta_venus": dados[:, 2],
                "delta_terra": dados[:, 3],
                "delta_marte": dados[:, 4],
                "delta_jupiter": dados[:, 5],
                "delta_saturno": dados[:, 6],
                "delta_urano": dados[:, 7],
                "delta_netuno": dados[:, 8],
            }
        )

    @property
    def size(self) -> int:
        return self.dtau.size


@dataclass
class DataFileDtauA:
    a: np.ndarray[np.float64]
    dtau_max_ec: np.ndarray[np.float64]
    dtau_max_verlet: np.ndarray[np.float64]
    a_32: np.ndarray[np.float64]

    @classmethod
    def from_file(cls, file: str) -> Self:
        dados = np.loadtxt(file)
        return cls(
            **{
                "a": dados[:, 0],
                "dtau_max_ec": dados[:, 1],
                "dtau_max_verlet": dados[:, 2],
                "a_32": dados[:, 3],
            }
        )

    @property
    def size(self) -> int:
        return self.a.size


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


def trajetorias_orbitas_circulares_gif() -> None:
    """
    TODO: para fazer gifs

    ```python
    from matplotlib.animation import FuncAnimation, PillowWriter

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
    ```
    """


def trajetorias_orbitas_circulares() -> None:

    fig_traj, axes_traj = plt.subplots(
        nrows=len(PLANETAS),
        ncols=len(PLANETAS[0]),
        figsize=(16, 10),
        layout="constrained",
    )

    fig_energy, axes_energy = plt.subplots(
        nrows=len(PLANETAS),
        ncols=len(PLANETAS[0]),
        figsize=(16, 10),
        layout="constrained",
    )

    for i in range(axes_traj.shape[0]):
        for j in range(axes_traj.shape[1]):
            planeta = PLANETAS[i][j]

            axes_traj[i, j].set_title(f"{planeta.capitalize()}")
            axes_traj[i, j].set_aspect("equal", adjustable="box")
            axes_traj[i, j].grid(True, linestyle=":", alpha=0.6)

            axes_energy[i, j].set_title(f"{planeta.capitalize()}")
            axes_energy[i, j].grid(True, linestyle=":", alpha=0.6)

            d0 = DataFileTrajetoria.from_file(
                file=f"data/tarefa-1b-euler-cromer-{planeta}.dat",
            )

            d1 = DataFileTrajetoria.from_file(
                file=f"data/tarefa-1b-verlet-{planeta}.dat",
            )

            axes_traj[i, j].plot(
                d0.rhox,
                d0.rhoy,
                color="red",
                linestyle="-",
                linewidth=1.0,
                alpha=1.0,
                label="EC",
            )

            axes_traj[i, j].plot(
                d1.rhox,
                d1.rhoy,
                color="blue",
                linestyle="-",
                linewidth=1.0,
                alpha=1.0,
                label="Verlet",
            )

            axes_energy[i, j].plot(
                d0.tau,
                d0.energy,
                color="red",
                linestyle="-",
                linewidth=1.0,
                alpha=1.0,
                label="EC",
            )

            axes_energy[i, j].plot(
                d1.tau,
                d1.energy,
                color="blue",
                linestyle="-",
                linewidth=1.0,
                alpha=1.0,
                label="Verlet",
            )

    handles, labels = axes_traj[0, 0].get_legend_handles_labels()

    fig_traj.legend(handles, labels, loc="upper right", bbox_to_anchor=(0.98, 0.98))
    fig_traj.align_labels()
    fig_traj.supxlabel(r"Posição $x$")
    fig_traj.supylabel(r"Posição $y$")
    fig_traj.suptitle(r"Tarefa 1b: Movimento Circular dos Planetas")
    fig_traj.savefig("images/grafico_tarefa1b_orbitas_circulares.png", dpi=300)

    fig_energy.legend(handles, labels, loc="upper right", bbox_to_anchor=(0.98, 0.98))
    fig_energy.align_labels()
    fig_energy.supxlabel(r"$\tau$ ($ano \, / \, 2\pi$)")
    fig_energy.supylabel(r"$\epsilon(\tau)$ ($GMm/UA$)")
    fig_energy.suptitle(r"Tarefa 1d: Energia $\epsilon(\tau)$")
    fig_energy.savefig("images/grafico_tarefa1d_grafico_energia.png", dpi=300)


def grafico_desvio_orbital_delta_tau() -> None:

    fig, axes = plt.subplots(
        nrows=len(PLANETAS),
        ncols=len(PLANETAS[0]),
        figsize=(16, 10),
        layout="constrained",
    )

    d0 = DataFileDeltaTau.from_file(
        file="data/tarefa-1c-delta-tau-euler-cromer.dat",
    )

    d1 = DataFileDeltaTau.from_file(
        file="data/tarefa-1c-delta-tau-verlet.dat",
    )

    for i in range(axes.shape[0]):
        for j in range(axes.shape[1]):
            planeta = PLANETAS[i][j]

            axes[i, j].set_title(f"{planeta.capitalize()}")
            axes[i, j].set_xscale("log")
            axes[i, j].set_yscale("log")
            axes[i, j].grid(True, linestyle=":", alpha=0.6, which="both")

            delta_ec = getattr(d0, f"delta_{planeta}")
            delta_v = getattr(d1, f"delta_{planeta}")

            axes[i, j].plot(
                d0.dtau,
                delta_ec,
                color="red",
                linestyle="-",
                linewidth=1.0,
                alpha=1.0,
                label="EC",
            )

            axes[i, j].plot(
                d1.dtau,
                delta_v,
                color="blue",
                linestyle="-",
                linewidth=1.0,
                alpha=1.0,
                label="Verlet",
            )

            axes[i, j].axhline(
                1e-3,
                color="black",
                linestyle="--",
                linewidth=1.0,
                alpha=0.7,
                label=r"$\delta = 10^{-3}$",
            )

    handles, labels = axes[0, 0].get_legend_handles_labels()
    fig.legend(handles, labels, loc="upper right", bbox_to_anchor=(0.98, 0.98))

    fig.align_labels()
    fig.supxlabel(r"Passo temporal $\Delta\tau$")
    fig.supylabel(
        r"Desvio orbital $\delta = (\rho_{\mathrm{máx}}/\rho_{\mathrm{mín}}) - 1$"
    )
    fig.suptitle(
        r"Tarefa 1c: Estabilidade Orbital $\delta(\Delta\tau)$ para cada planeta"
    )

    fig.savefig("images/grafico_tarefa1c_delta_vs_dtau.png", dpi=300)


def grafico_3a_lei_kepler():

    fig, ax = plt.subplots(figsize=(10, 4))

    data = DataFileDtauA.from_file(file="data/tarefa-1c-dtau-max-a.dat")

    ax.plot(
        data.a_32,
        data.dtau_max_ec,
        color="red",
        linestyle="--",
        linewidth=1.0,
        label="EC",
        marker="o",
        markersize=6,
        alpha=0.9,
    )

    ax.plot(
        data.a_32,
        data.dtau_max_verlet,
        color="blue",
        linestyle="--",
        linewidth=1.0,
        label="Verlet",
        marker="s",
        markersize=6,
        alpha=0.9,
    )

    ax.legend(loc="upper left")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlabel(r"$\Delta\tau_{\mathrm{max}}$")
    ax.set_ylabel(r"$a^{3/2}$ ($\text{UA}^{3/2}$)")
    ax.grid(True, linestyle=":", alpha=0.6, which="both")

    fig.suptitle(
        r"Verificação da 3ª Lei de Kepler: $\Delta\tau_{\mathrm{max}} \propto a^{3/2}$",
        fontsize=12,
    )
    fig.savefig("images/grafico_tarefa1c_dtau_max_a.png", dpi=300)


if __name__ == "__main__":
    trajetorias_orbitas_circulares()
    grafico_desvio_orbital_delta_tau()
    grafico_3a_lei_kepler()
