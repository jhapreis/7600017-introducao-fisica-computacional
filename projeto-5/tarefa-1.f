! TODO: implementação do método de Euler-Cromer
! TODO: implementação do método de Verlet (precisamos do Euler para iniciar)
! TODO: fazer para os demais planetas além da Terra?
! TODO: definir valores iniciais para as velocidades
! TODO: implementar o cálculo de delta = rho_max / rho_min - 1; fazer o gráfico para vários dtau

	implicit none
	
	integer n
	double precision dtau
	double precision a_terra

	parameter(n    = 5)     ! Número de revoluções
	parameter(dtau = 5.0d-2)
	
	! Valores dos semi-eixos maiores, em unidades astronômicas
	parameter(a_terra = 1.0d0)

	open(unit=20, file="tarefa-1a-orbitas-circulares-terra.dat")

	call orbitas_circulares(20, n, a_terra, dtau)

	close(20)

	stop
	end


	! ==============================================================
	! SUBROTINAS
	! ==============================================================

	! --------------------------------------------------------------
	! Subrotina para a simulação das órbitas circulares
	!	Iniciamos com o método de Euler-Cromer
	! 	para obter os pontos iniciais para o método de Verlet
	! --------------------------------------------------------------
	subroutine orbitas_circulares(iunit, n, a, dtau)
		implicit none
		integer iunit, n
		double precision a, dtau

		double precision vector_module_xy, quadrante_xy
		double precision v0_orbita_circular
		double precision deg
		
		integer i
		double precision tau, tau_ciclo
		double precision rho, rhox, rhoy
		double precision v, vx, vy
		
		! TODO: pode ser mais interessante considerar que, quando x e y trocam de sinal, concluímos 1/2 período
		! 	daí, precisamos lembrar do momento onde ocorre a troca de sinal pela segunda vez e,
		! 	com isso, saberemos que concluímos um ciclo
		! Obs.: não dá para fazer isso dessa forma, porque ele cruza primeiro o 2º quadrante
		! 	(mudando o sinal do x) e só depois muda o do y.
		! Precisamos de um controle para definir qual quadrante ele está e armazenar as informações dos quadrantes
		! 	antes e depois, para comparar a passagem do 4º para o 1º
		! integer meio_periodo
		
		integer quadrante0, quadrante1

		! Condições iniciais
		i         = 0
		tau       = 0.0d0
		tau_ciclo = 0.0d0
		rhox      = a
		rhoy      = 0.0d0
		vx        = 0.0d0
		vy        = v0_orbita_circular(a)

		do while(i.lt.n)
			quadrante0 = quadrante_xy(rhox, rhoy)
			
			v   = vector_module_xy(vx,   vy)
			rho = vector_module_xy(rhox, rhoy)
			
			write(iunit, *) tau, rho, rhox, rhoy, v, vx, vy
			
			vx = vx - rhox / rho**3 * dtau
			vy = vy - rhoy / rho**3 * dtau
			
			rhox = rhox + vx * dtau
			rhoy = rhoy + vy * dtau
			
			tau = tau + dtau
			tau_ciclo = tau_ciclo + dtau
			
			quadrante1 = quadrante_xy(rhox, rhoy)
			
			if( (quadrante0.eq.4).and.(quadrante1.eq.1) ) then
				i = i + 1
				print *, 'cruzamos o quadrante 1 novamente', i
			end if
			
		end do
	return
	end


	! ==============================================================
	! FUNÇÕES
	! ==============================================================

	! --------------------------------------------------------------
	! Função para o cálculo do módulo de um vetor dadas
	! 	suas coordenadas (x, y)
	! --------------------------------------------------------------
	double precision function vector_module_xy(x, y)
		implicit none
		double precision x, y
		vector_module_xy = sqrt(x**2 + y**2)
	return
	end

	! --------------------------------------------------------------
	! Função que calcula a velocidade inicial
	! 	necessária para realizar uma órbita circular
	! 	a partir do valor do semieixo maior
	! --------------------------------------------------------------
	double precision function v0_orbita_circular(a)
		implicit none
		double precision a	
		v0_orbita_circular = 1.0d0 / sqrt(a)
	return
	end

	! ----------------------------------------------------------------
	! Função que define o quadrante atual
	!	baseado nas coordenadas (x,y)
	! 	- 1º quadrante: x >= 0 e y >= 0
	! 	- 2º quadrante: x < 0  e y >= 0
	! 	- 3º quadrante: x < 0  e y < 0
	! 	- 4º quadrante: x >= 0 e y < 0
	! ----------------------------------------------------------------
	double precision function quadrante_xy(x, y)
		implicit none
		double precision x, y
		if( (x.ge.0.0d0).and.(y.ge.0.0d0) ) then
			quadrante_xy = 1
		else if( (x.lt.0.0d0).and.(y.ge.0.0d0) ) then
			quadrante_xy = 2
		else if( (x.lt.0.0d0).and.(y.lt.0.0d0) ) then
			quadrante_xy = 3
		else if ( (x.ge.0.0d0).and.(y.lt.0.0d0) ) then
			quadrante_xy = 4
		else
			print *, '[ERROR] Coordenadas com quadrante inválido'
		end if
	return
	end

	double precision function deg(theta)
		implicit none
		double precision theta
		double precision pi
		parameter(pi=acos(-1.0d0))
		deg = theta * 180.0d0 / pi
	return
	end

