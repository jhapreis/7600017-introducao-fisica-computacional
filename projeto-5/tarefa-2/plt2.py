import os
import numpy as np
import matplotlib.pyplot as plt

# Cria pasta de saída para as figuras
os.makedirs("fig", exist_ok=True)

# Configuração visual padrão para o relatório
plt.rcParams.update(
    {
        "font.size": 11,
        "axes.labelsize": 12,
        "axes.titlesize": 12,
        "legend.fontsize": 9.5,
        "figure.dpi": 300,
        "axes.grid": True,
        "grid.alpha": 0.3,
        "grid.linestyle": "--",
    }
)


# ======================================================================
# 1. CONDIÇÃO DE FECHAMENTO E EXCENTRICIDADE e(alpha)
# ======================================================================
def plot_fechamento_excentricidade():
    # Colunas: alpha(0), a(1), dtau(2), n_voltas(3), n_max(4),
    #          fechou(5), e(6), a_elipse(7), T(8), T2/a3(9)
    dados = np.loadtxt("data/tarefa-2a-orbitas-fechadas.dat")
    alpha = dados[:, 0]
    fechou = dados[:, 5]
    e_num = dados[:, 6]

    fechadas = fechou == 1
    alpha_esc = np.sqrt(2.0)

    # Curva teórica para órbitas ligadas: e = |1 - alpha^2|
    alpha_teo = np.linspace(0.5, alpha_esc, 400)
    e_teo = np.abs(1.0 - alpha_teo**2)

    _fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(8, 6.5), sharex=True)

    # Painel superior: indicador de fechamento
    ax1.step(
        alpha, fechou, where="mid", color="navy", lw=1.8, label="Simulação (Verlet)"
    )
    ax1.axvline(
        alpha_esc,
        color="crimson",
        ls="--",
        lw=1.4,
        label=r"Limite de escape ($\alpha = \sqrt{2} \approx 1{,}414$)",
    )
    ax1.set_ylabel("Órbita fechada (0 ou 1)")
    ax1.set_yticks([0, 1])
    ax1.set_ylim(-0.15, 1.2)
    ax1.set_title("Condição de Fechamento Orbital e Excentricidade")
    ax1.legend(loc="upper right")

    # Painel inferior: excentricidade numérica vs. teórica
    ax2.plot(alpha_teo, e_teo, "k-", lw=1.5, label=r"Teórico: $e = |1 - \alpha^2|$")
    ax2.plot(
        alpha[fechadas],
        e_num[fechadas],
        "o",
        color="royalblue",
        markersize=4,
        alpha=0.85,
        label="Simulação (órbitas fechadas)",
    )
    ax2.axvline(alpha_esc, color="crimson", ls="--", lw=1.4)
    ax2.set_xlabel(r"Razão de velocidade inicial $\alpha = v_0 / v_{\mathrm{circ}}$")
    ax2.set_ylabel("Excentricidade $e$")
    ax2.set_ylim(-0.05, 1.08)
    ax2.legend(loc="upper left")

    plt.tight_layout()
    plt.savefig("fig/fig1_fechamento_excentricidade.png")
    plt.close()


# ======================================================================
# 2. PRIMEIRA LEI DE KEPLER: TRAJETÓRIAS FECHADAS E ABERTAS
# ======================================================================
def plot_primeira_lei():
    casos = [
        (
            "data/tarefa-2a-kepler-alpha=070.dat",
            r"$\alpha = 0{,}70$ (elipse interna)",
            "tab:blue",
            "-",
        ),
        (
            "data/tarefa-2a-kepler-alpha=100.dat",
            r"$\alpha = 1{,}00$ (círculo)",
            "tab:green",
            "-",
        ),
        (
            "data/tarefa-2a-kepler-alpha=120.dat",
            r"$\alpha = 1{,}20$ (elipse externa)",
            "tab:orange",
            "-",
        ),
        (
            "data/tarefa-2a-kepler-alpha=sqrt2.dat",
            r"$\alpha = \sqrt{2}$ (parábola)",
            "tab:red",
            "--",
        ),
        (
            "data/tarefa-2a-kepler-alpha=160.dat",
            r"$\alpha = 1{,}60$ (hipérbole)",
            "tab:purple",
            "-.",
        ),
    ]

    _fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11, 5))

    # Painel esquerdo: detalhe das órbitas fechadas (1ª Lei: Sol no foco)
    for arq, rotulo, cor, estilo in casos[:3]:
        # Subamostragem [::20] evita lentidão com arquivos grandes
        traj = np.loadtxt(arq)[::20]
        x, y = traj[:, 1], traj[:, 2]
        ax1.plot(x, y, color=cor, ls=estilo, lw=1.6, label=rotulo)

    ax1.plot(
        0,
        0,
        "o",
        color="gold",
        markeredgecolor="darkorange",
        markersize=10,
        zorder=5,
        label="Sol (foco)",
    )
    ax1.plot(1, 0, "kx", markersize=7, zorder=5, label=r"Posição inicial $(a, 0)$")
    ax1.set_aspect("equal", adjustable="box")
    ax1.set_xlim(-2.8, 1.3)
    ax1.set_ylim(-2.05, 2.05)
    ax1.set_xlabel("$x$ (UA)")
    ax1.set_ylabel("$y$ (UA)")
    ax1.set_title("1ª Lei de Kepler: Órbitas Fechadas")
    ax1.legend(loc="lower left", fontsize=8.5)

    # Painel direito: visão ampla incluindo trajetórias abertas
    for arq, rotulo, cor, estilo in casos:
        traj = np.loadtxt(arq)[::20]
        x, y = traj[:, 1], traj[:, 2]
        ax2.plot(x, y, color=cor, ls=estilo, lw=1.6, label=rotulo)

    ax2.plot(
        0,
        0,
        "o",
        color="gold",
        markeredgecolor="darkorange",
        markersize=9,
        zorder=5,
        label="Sol",
    )
    ax2.set_aspect("equal", adjustable="box")
    ax2.set_xlim(-8.0, 4.0)
    ax2.set_ylim(-2.0, 10.0)
    ax2.set_xlabel("$x$ (UA)")
    ax2.set_ylabel("$y$ (UA)")
    ax2.set_title("Transição para Órbitas Abertas")
    ax2.legend(loc="upper left", fontsize=8.5)

    plt.tight_layout()
    plt.savefig("fig/fig2_primeira_lei_orbitas.png")
    plt.close()


# ======================================================================
# 3. SEGUNDA LEI DE KEPLER: TAXA dA/dtau CONSTANTE
# ======================================================================
def plot_segunda_lei():
    casos = [
        ("data/tarefa-2a-kepler-alpha=070.dat", 0.70, "tab:blue"),
        ("data/tarefa-2a-kepler-alpha=120.dat", 1.20, "tab:orange"),
    ]

    _fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(8.5, 6.2), sharex=True)

    for arq, alpha_val, cor in casos:
        # Colunas: tau(0), x(1), y(2), rho(3), dA(4), dA/dtau(5), energia(6)
        traj = np.loadtxt(arq)[::20]
        tau = traj[:, 0]
        rho = traj[:, 3]
        taxa_area = traj[:, 5]

        # Limita aos primeiros 15 anos adimensionais para visualizar bem os ciclos
        mask = tau <= 15.0
        ax1.plot(
            tau[mask],
            rho[mask],
            color=cor,
            lw=1.6,
            label=rf"$\alpha = {alpha_val:.2f}$",
        )

        taxa_teo = 0.5 * alpha_val  # (1/2) * alpha * sqrt(a), com a = 1
        ax2.plot(
            tau[mask],
            taxa_area[mask],
            color=cor,
            lw=1.8,
            label=rf"Simulação ($\alpha = {alpha_val:.2f}$)",
        )
        ax2.axhline(
            taxa_teo,
            color="black",
            ls=":",
            lw=1.1,
            label=(
                rf"Teórico $\frac{{1}}{{2}}\alpha\sqrt{{a}} = {taxa_teo:.2f}$"
                if np.isclose(alpha_val, 0.70, rtol=1e-09, atol=1e-09)
                else rf"Teórico $= {taxa_teo:.2f}$"
            ),
        )

    ax1.set_ylabel(r"Distância radial $\rho$ (UA)")
    ax1.set_title(r"2ª Lei de Kepler: Variação Radial vs. Constância da Taxa $dA/d\tau$")
    ax1.legend(loc="upper right")

    ax2.set_xlabel(r"Tempo adimensional $\tau$")
    ax2.set_ylabel(r"Velocidade $\Delta A / \Delta\tau$")
    ax2.set_ylim(0.25, 0.70)
    ax2.legend(loc="center right", ncol=2)

    plt.tight_layout()
    plt.savefig("fig/fig3_segunda_lei_areas.png")
    plt.close()


# ======================================================================
# 4. TERCEIRA LEI DE KEPLER: T^2 / a^3 = 4*pi^2
# ======================================================================
def plot_terceira_lei():
    dados = np.loadtxt("data/tarefa-2a-orbitas-fechadas.dat")
    fechadas = dados[:, 5] == 1

    alpha = dados[fechadas, 0]
    a_elipse = dados[fechadas, 7]
    periodo = dados[fechadas, 8]
    razao = dados[fechadas, 9]

    const_kepler = 4.0 * np.pi**2

    _fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11, 4.6))

    # Painel esquerdo: T^2 vs a_elipse^3
    a3_teo = np.linspace(0, np.max(a_elipse**3) * 1.05, 200)
    ax1.plot(
        a3_teo,
        const_kepler * a3_teo,
        "k-",
        lw=1.5,
        label=r"Teórico: $T^2 = 4\pi^2 a_{\mathrm{elipse}}^3$",
    )
    ax1.plot(
        a_elipse**3,
        periodo**2,
        "o",
        color="teal",
        markersize=4.5,
        label="Simulação (Verlet)",
    )
    ax1.set_xlabel(r"$a_{\mathrm{elipse}}^3$ ($\mathrm{UA}^3$)")
    ax1.set_ylabel(r"$T^2$ ($\tau^2$)")
    ax1.set_title(r"3ª Lei de Kepler: Proporcionalidade $T^2 \propto a^3$")
    ax1.legend(loc="upper left")

    # Painel direito: razão T^2 / a^3 ao longo de alpha
    ax2.axhline(
        const_kepler,
        color="crimson",
        ls="--",
        lw=1.5,
        label=rf"$4\pi^2 \approx {const_kepler:.4f}$",
    )
    ax2.plot(
        alpha,
        razao,
        "o-",
        color="teal",
        markersize=3.5,
        lw=1.0,
        label=r"$T^2 / a_{\mathrm{elipse}}^3$ simulado",
    )
    ax2.set_xlabel(r"Razão de velocidade inicial $\alpha$")
    ax2.set_ylabel(r"$T^2 / a_{\mathrm{elipse}}^3$")
    ax2.set_ylim(const_kepler * 0.995, const_kepler * 1.005)
    ax2.set_title("Constante de Kepler nas Órbitas Fechadas")
    ax2.legend(loc="upper left")

    plt.tight_layout()
    plt.savefig("fig/fig4_terceira_lei_kepler.png")
    plt.close()


# ======================================================================
# 5. DIAGNÓSTICO ADICIONAL: CONSERVAÇÃO DA ENERGIA MECÂNICA
# ======================================================================
def plot_energia():
    casos = [
        (
            "data/tarefa-2a-kepler-alpha=070.dat",
            r"$\alpha = 0{,}70$ ($\epsilon < 0$)",
            "tab:blue",
        ),
        (
            "data/tarefa-2a-kepler-alpha=100.dat",
            r"$\alpha = 1{,}00$ ($\epsilon < 0$)",
            "tab:green",
        ),
        (
            "data/tarefa-2a-kepler-alpha=120.dat",
            r"$\alpha = 1{,}20$ ($\epsilon < 0$)",
            "tab:orange",
        ),
        (
            "data/tarefa-2a-kepler-alpha=sqrt2.dat",
            r"$\alpha = \sqrt{2}$ ($\epsilon = 0$)",
            "tab:red",
        ),
        (
            "data/tarefa-2a-kepler-alpha=160.dat",
            r"$\alpha = 1{,}60$ ($\epsilon > 0$)",
            "tab:purple",
        ),
    ]

    _fig, ax = plt.subplots(figsize=(8, 4.5))
    for arq, rotulo, cor in casos:
        traj = np.loadtxt(arq)[::20]
        tau, energ = traj[:, 0], traj[:, 6]
        mask = tau <= 20.0
        ax.plot(tau[mask], energ[mask], color=cor, lw=1.6, label=rotulo)

    ax.axhline(0.0, color="black", ls=":", lw=1.1)
    ax.set_xlabel(r"Tempo adimensional $\tau$")
    ax.set_ylabel(r"Energia específica $\epsilon$")
    ax.set_title("Conservação da Energia Mecânica Específica (Método de Verlet)")
    ax.legend(loc="best", ncol=2)

    plt.tight_layout()
    plt.savefig("fig/fig5_conservacao_energia.png")
    plt.close()


if __name__ == "__main__":
    plot_fechamento_excentricidade()
    plot_primeira_lei()
    plot_segunda_lei()
    plot_terceira_lei()
    plot_energia()
    print("Gráficos gerados com sucesso na pasta 'fig/'.")
