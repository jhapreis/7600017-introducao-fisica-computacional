! TODO: implementação do método de Euler-Cromer
! TODO: implementação do método de Verlet (precisamos do Euler para iniciar)
! TODO: fazer para os demais planetas além da Terra?
! TODO: definir valores iniciais para as velocidades
! TODO: implementar o cálculo de delta = rho_max / rho_min - 1; fazer o gráfico para vários dtau

	implicit none
	
	integer n
	double precision dtau
	double precision dtau_var
	double precision a_mercurio, delta_mercurio
	double precision a_venus, delta_venus
	double precision a_terra, delta_terra
	double precision a_marte, delta_marte
	double precision a_jupiter, delta_jupiter
	double precision a_saturno, delta_saturno
	double precision a_urano, delta_urano
	double precision a_netuno, delta_netuno

	parameter(n = 5) ! Número de revoluções consideradas no problema
	
	! Valores dos semi-eixos maiores, em unidades astronômicas
	parameter(a_mercurio = 0.39d0)
	parameter(a_venus    = 0.72d0)
	parameter(a_terra    = 1.0d0)
	parameter(a_marte    = 1.52d0)
	parameter(a_jupiter  = 5.20d0)
	parameter(a_saturno  = 9.58d0)
	parameter(a_urano    = 19.2d0)
	parameter(a_netuno   = 30.1d0)

	print *, "Iniciando subrotinas de Trajetórias para Euler-Cromer"

	dtau = 1.0d-2

	open(unit=20, file="data/tarefa-1b-euler-cromer-mercurio.dat")
	open(unit=21, file="data/tarefa-1b-euler-cromer-venus.dat")
	open(unit=22, file="data/tarefa-1b-euler-cromer-terra.dat")
	open(unit=23, file="data/tarefa-1b-euler-cromer-marte.dat")
	open(unit=24, file="data/tarefa-1b-euler-cromer-jupiter.dat")
	open(unit=25, file="data/tarefa-1b-euler-cromer-saturno.dat")
	open(unit=26, file="data/tarefa-1b-euler-cromer-urano.dat")
	open(unit=27, file="data/tarefa-1b-euler-cromer-netuno.dat")

	call orbitas_euler_cromer(20, n, a_mercurio, dtau, delta_mercurio)
	call orbitas_euler_cromer(21, n, a_venus   , dtau, delta_venus)
	call orbitas_euler_cromer(22, n, a_terra   , dtau, delta_terra)
	call orbitas_euler_cromer(23, n, a_marte   , dtau, delta_marte)
	call orbitas_euler_cromer(24, n, a_jupiter , dtau, delta_jupiter)
	call orbitas_euler_cromer(25, n, a_saturno , dtau, delta_saturno)
	call orbitas_euler_cromer(26, n, a_urano   , dtau, delta_urano)
	call orbitas_euler_cromer(27, n, a_netuno  , dtau, delta_netuno)

	close(20)
	close(21)
	close(22)
	close(23)
	close(24)
	close(25)
	close(26)
	close(27)



	print *, "Iniciando subrotinas de Trajetórias para Verlet"

	dtau = 1.0d-2

	open(unit=30, file="data/tarefa-1b-verlet-mercurio.dat")
	open(unit=31, file="data/tarefa-1b-verlet-venus.dat")
	open(unit=32, file="data/tarefa-1b-verlet-terra.dat")
	open(unit=33, file="data/tarefa-1b-verlet-marte.dat")
	open(unit=34, file="data/tarefa-1b-verlet-jupiter.dat")
	open(unit=35, file="data/tarefa-1b-verlet-saturno.dat")
	open(unit=36, file="data/tarefa-1b-verlet-urano.dat")
	open(unit=37, file="data/tarefa-1b-verlet-netuno.dat")

	call orbitas_verlet(30, n, a_mercurio, dtau, delta_mercurio)
	call orbitas_verlet(31, n, a_venus   , dtau, delta_venus)
	call orbitas_verlet(32, n, a_terra   , dtau, delta_terra)
	call orbitas_verlet(33, n, a_marte   , dtau, delta_marte)
	call orbitas_verlet(34, n, a_jupiter , dtau, delta_jupiter)
	call orbitas_verlet(35, n, a_saturno , dtau, delta_saturno)
	call orbitas_verlet(36, n, a_urano   , dtau, delta_urano)
	call orbitas_verlet(37, n, a_netuno  , dtau, delta_netuno)

	close(30)
	close(31)
	close(32)
	close(33)
	close(34)
	close(35)
	close(36)
	close(37)



	print *, "Executando cálculo da estabilidade das órbitas"

	open(unit=40, file="data/tarefa-1c-delta-tau-euler-cromer.dat")
	open(unit=41, file="data/tarefa-1c-delta-tau-verlet.dat")
	
	dtau = 1.0d-4
	do while(dtau.le.1.0d-1)

	call orbitas_euler_cromer(0, n, a_mercurio, dtau, delta_mercurio)
	call orbitas_euler_cromer(0, n, a_venus   , dtau, delta_venus)
	call orbitas_euler_cromer(0, n, a_terra   , dtau, delta_terra)
	call orbitas_euler_cromer(0, n, a_marte   , dtau, delta_marte)
	call orbitas_euler_cromer(0, n, a_jupiter , dtau, delta_jupiter)
	call orbitas_euler_cromer(0, n, a_saturno , dtau, delta_saturno)
	call orbitas_euler_cromer(0, n, a_urano   , dtau, delta_urano)
	call orbitas_euler_cromer(0, n, a_netuno  , dtau, delta_netuno)

	write(40, *)
     & 	dtau,
     & 	delta_mercurio,
     &  	delta_venus,
     & 	delta_terra,
     & 	delta_marte,
     & 	delta_jupiter,
     & 	delta_saturno,
     & 	delta_urano,
     &		delta_netuno

	call orbitas_verlet(0, n, a_mercurio, dtau, delta_mercurio)
	call orbitas_verlet(0, n, a_venus   , dtau, delta_venus)
	call orbitas_verlet(0, n, a_terra   , dtau, delta_terra)
	call orbitas_verlet(0, n, a_marte   , dtau, delta_marte)
	call orbitas_verlet(0, n, a_jupiter , dtau, delta_jupiter)
	call orbitas_verlet(0, n, a_saturno , dtau, delta_saturno)
	call orbitas_verlet(0, n, a_urano   , dtau, delta_urano)
	call orbitas_verlet(0, n, a_netuno  , dtau, delta_netuno)

	write(41, *)
     & 	dtau,
     & 	delta_mercurio,
     &  	delta_venus,
     & 	delta_terra,
     & 	delta_marte,
     & 	delta_jupiter,
     & 	delta_saturno,
     & 	delta_urano,
     &		delta_netuno

	dtau = dtau * 1.2d0

	end do

	close(40)
	close(41)

	print *, "Finalizado!"

	stop
	end






	! ==============================================================
	! SUBROTINAS
	! ==============================================================

	! --------------------------------------------------------------
	! Subrotina para a simulação das órbitas circulares
	! 	com o método de Euler Cromer
	! TODO: pode ser mais interessante considerar que, quando x e y trocam de sinal, concluímos 1/2 período
	! 	daí, precisamos lembrar do momento onde ocorre a troca de sinal pela segunda vez e,
	! 	com isso, saberemos que concluímos um ciclo
	! Obs.: não dá para fazer isso dessa forma, porque ele cruza primeiro o 2º quadrante
	! 	(mudando o sinal do x) e só depois muda o do y.
	! Precisamos de um controle para definir qual quadrante ele está e armazenar as informações dos quadrantes
	! 	antes e depois, para comparar a passagem do 4º para o 1º
	! integer meio_periodo
	! --------------------------------------------------------------
	subroutine orbitas_euler_cromer(iunit, n, a, dtau, delta)
		implicit none
		integer iunit, n
		double precision a, dtau, delta

		integer quadrante_xy
		double precision vector_module_xy
		double precision v0_orbita_circular
		double precision energy
		
		integer i, quadrante0, quadrante1
		double precision tau
		double precision rho, rhox, rhoy
		double precision v, vx, vy
		double precision rhomax, rhomin
		double precision E

		! Condições iniciais
		i    = 0
		tau  = 0.0d0
		rhox = a
		rhoy = 0.0d0
		rho  = vector_module_xy(rhox, rhoy)
		vx   = 0.0d0
		vy   = v0_orbita_circular(a)
		
		rhomax = rho
		rhomin = rho

		do while(i.lt.n)
			quadrante0 = quadrante_xy(rhox, rhoy)
			
			v   = vector_module_xy(vx,   vy)
			rho = vector_module_xy(rhox, rhoy)
			E   = energy(rho, v)
			
			if(rho.gt.rhomax) rhomax = rho
			if(rho.lt.rhomin) rhomin = rho
			
			if(iunit.gt.0) then
				write(iunit, *) tau, rho,rhox,rhoy, v,vx,vy, E
			end if
			
			vx = vx - rhox / rho**3 * dtau
			vy = vy - rhoy / rho**3 * dtau
			
			rhox = rhox + vx * dtau
			rhoy = rhoy + vy * dtau
			
			tau = tau + dtau
			
			quadrante1 = quadrante_xy(rhox, rhoy)
			
			! Quando cruzamos o 1º quadrante novamente, completamos uma volta
			if( (quadrante0.eq.4).and.(quadrante1.eq.1) ) then
				i = i + 1
				! print *, 'cruzamos o quadrante 1 novamente', i
			end if
		end do
		
		delta = rhomax / rhomin - 1.0d0
	return
	end

	! --------------------------------------------------------------
	! Subrotina para a simulação das órbitas circulares
	! 	com o método de Verlet (iniciando com Euler Cromer)
	! 
	! Para o Método de Verlet, usamos que:
	! 	rhox_{i+1} = 2*rhox_i - rhox_{i-1} - rhox_i/rho_i**3 * dtau**2
	! 	vx_i = (rhox_{i+1} - rhox{i-1}) / 2*dtau
	! --------------------------------------------------------------

	subroutine orbitas_verlet(iunit, n, a, dtau, delta)
		implicit none
		integer iunit, n
		double precision a, dtau, delta

		integer quadrante_xy
		double precision vector_module_xy
		double precision v0_orbita_circular
		double precision energy
		
		integer i, quadrante0, quadrante1
		double precision tau
		double precision rhox0, rhox1, rhox2
		double precision rhoy0, rhoy1, rhoy2
		double precision rho
		double precision v, vx, vy
		double precision ax, ay
		double precision rhomax, rhomin
		double precision E

		! Condições iniciais
		i     = 0
		tau   = 0.0d0
		rhox0 = a
		rhoy0 = 0.0d0
		vx    = 0.0d0
		vy    = v0_orbita_circular(a)
		
		! Primeiro passo pela Série de Taylor
		! TODO: usar o método de Euler com menor dtau?
		rho   = vector_module_xy(rhox0, rhoy0)
		ax    = -rhox0 / rho**3
		ay    = -rhoy0 / rho**3
		rhox1 = rhox0 + vx * dtau + 1.0d0/2.0d0 * ax * dtau**2
		rhoy1 = rhoy0 + vy * dtau + 1.0d0/2.0d0 * ay * dtau**2
		
		rhomax = rho
		rhomin = rho
		
		do while(i.lt.n)
			
			quadrante0 = quadrante_xy(rhox1, rhoy1)
			
			rho   = vector_module_xy(rhox1, rhoy1)
			rhox2 = 2.0d0*rhox1 - rhox0 - rhox1/rho**3 * dtau**2
			rhoy2 = 2.0d0*rhoy1 - rhoy0 - rhoy1/rho**3 * dtau**2
			
			if(rho.gt.rhomax) rhomax = rho
			if(rho.lt.rhomin) rhomin = rho
			
			vx = (rhox2 - rhox0) / (2.0d0*dtau)
			vy = (rhoy2 - rhoy0) / (2.0d0*dtau)
			v  = vector_module_xy(vx, vy)
			
			E  = energy(rho, v)
			
			if(iunit.gt.0) then
				write(iunit, *) tau, rho,rhox1,rhoy1, v,vx,vy, E
     			end if
			
			rhox0 = rhox1
			rhoy0 = rhoy1
			rhox1 = rhox2
			rhoy1 = rhoy2
			tau   = tau + dtau
			
			quadrante1 = quadrante_xy(rhox1, rhoy1)
			if( (quadrante0.eq.4).and.(quadrante1.eq.1) ) then
				i = i + 1
			end if
		end do
		
		delta = rhomax / rhomin - 1.0d0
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
	integer function quadrante_xy(x, y)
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

	double precision function energy(rho, v)
		implicit none
		double precision rho, v
		energy = v**2 / 2.0d0 - 1.0d0/rho
	return
	end

