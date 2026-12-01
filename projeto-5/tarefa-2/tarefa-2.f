! Programa para a simulação de órbitas fechadas ou abertas
! 	usando o método de Verlet.
!  TODO: simulação apenas para o planeta Terra? (um planeta)

	implicit none
	
	double precision a
	double precision dtau

	parameter(dtau = 1.0d-4)
	parameter(a    = 1.0d0) ! Considerando somente o planeta Terra
	
	call variacao_alpha(a, dtau)
	call leis_kepler(a, dtau)
	
	stop
	end



	
	! ----------------------------------------------------------------
	! Subrotina para o comparativo das Leis de Kepler
	! ----------------------------------------------------------------
	subroutine leis_kepler(a, dtau)
		implicit none
		double precision a, dtau
		double precision r_(7) ! Não é usado aqui
	
		open(unit=30, file="data/tarefa-2a-kepler-alpha=070.dat")
		open(unit=31, file="data/tarefa-2a-kepler-alpha=100.dat")
		open(unit=32, file="data/tarefa-2a-kepler-alpha=120.dat")
		open(unit=33, file="data/tarefa-2a-kepler-alpha=sqrt2.dat")
		open(unit=34, file="data/tarefa-2a-kepler-alpha=160.dat")

		call verlet(30, 0.70d0     , a, dtau, 5, 15.0d0, r_)
		call verlet(31, 1.00d0     , a, dtau, 5, 15.0d0, r_)
		call verlet(32, 1.20d0     , a, dtau, 5, 15.0d0, r_)
		call verlet(33, sqrt(2.0d0), a, dtau, 5, 15.0d0, r_)
		call verlet(34, 1.60d0     , a, dtau, 5, 15.0d0, r_)
		
		close(30)
		close(31)
		close(32)
		close(33)
		close(34)
	return
	end

	! ----------------------------------------------------------------
	! Subrotina para a varredura de vários alpha
	! ----------------------------------------------------------------
	! Essa subrotina salva os resultados de cada simulação numa tabela
	! 	para poder comparar as diferentes condições que fazem uma
	! 	Órbita elíptica fechada ou não
	! ----------------------------------------------------------------
	subroutine variacao_alpha(a, dtau)
		implicit none
		double precision a, dtau
				
		double precision alpha, dalpha, alphamax
		double precision resultados(7)
		
		dalpha   = 0.01d0
		alpha    = 0.50d0
		alphamax = 1.80d0
		
		open(unit=20, file="data/tarefa-2a-orbitas-fechadas.dat")

		do while(alpha.le.alphamax)
			call verlet(0, alpha, a, dtau, 5, 1.0d3, resultados)

     			write(20, *)
     & 			alpha,
     & 			a,
     & 			dtau,
     & 			int(resultados(1)), ! n_voltas
     & 			int(resultados(2)), ! n_voltas_maximo
     & 			int(resultados(3)), ! elipse_fechou,
     & 			resultados(4), ! elipse_e,
     & 			resultados(5), ! elipse_a,
     & 			resultados(6), ! periodo,
     & 			resultados(7)  ! periodo**2/elipse_a**3

     			alpha = alpha + dalpha
		end do
		
		close(20)
	return
	end

	! ----------------------------------------------------------------
	! Subrotina para a execução do método de Verlet
	! ----------------------------------------------------------------
	! Como a subrotina está com vários parâmetros de saída,
	! 	é mais simples alocar tudo num só vetor de resultados:
	! 		1) número de voltas
	!		2) número de voltas máximo
	! 		3) elipse fechou (0 ou 1)
	! 		4) excentricidade da elipse 
	! 		5) semieixo a da elipse
	! 		6) periodo
	! 		7) razao de Kepler
	! ----------------------------------------------------------------
	subroutine verlet(
     & 		iunit,
     & 		alpha,
     & 		a,
     & 		dtau,
     & 		n_voltas_maximo,
     & 		n_periodos_maximo,
     & 		resultados
     & )
		implicit none
		integer iunit, n_voltas_maximo
		double precision n_periodos_maximo
		double precision alpha, a, dtau
		double precision resultados(7)
		
		double precision norm_theta
		double precision dArea
		double precision energia
		
		double precision pi
		double precision tau, tau_max
		double precision x0, x1, x2, vx0, vx, ax
		double precision y0, y1, y2, vy0, vy, ay
		double precision theta0, theta1, theta2, dtheta, theta
		double precision rho, rhomax, rhomin

		integer n_voltas, elipse_fechou
		double precision elipse_e, elipse_a, periodo, razao_kepler
		double precision dA

		parameter(pi=acos(-1.0d0))
		
		! Condições de parada (finalização)
		tau_max = n_periodos_maximo * 2.0d0*pi*a**(3.0d0/2.0d0)
		
		! Condições iniciais
		x0  = a
		y0  = 0.0d0
		vx0 = 0.0d0
		vy0 = alpha / sqrt(a)

		n_voltas = 0
		tau      = 0.0d0
		theta    = 0.0d0
		rhomax   = a
		rhomin   = a
		
		! Primeiro passo de Verlet (2a ordem da Série de Taylor)
		call aceleracao(x0, y0, ax, ay)
		x1 = x0 + vx0*dtau + 1.0d0/2.0d0 * ax * dtau**2
		y1 = y0 + vy0*dtau + 1.0d0/2.0d0 * ay * dtau**2
		
		do while(
     & 		(theta.lt.dble(n_voltas_maximo) * 2.0d0*pi)
     & 		.and.(tau.le.tau_max)
     & 	)
     
			theta1 = atan2(y0, x0)
			theta2 = atan2(y1, x1)
			dtheta = norm_theta(theta2 - theta1)
			
			! Para o cálculo da excentricidade da elipse
			rho = sqrt(x0**2 + y0**2)
			if(rho.gt.rhomax) rhomax = rho
			if(rho.lt.rhomin) rhomin = rho
			
			call aceleracao(x1, y1, ax, ay)
			x2 = 2.0d0*x1 - x0 + ax * dtau**2
			y2 = 2.0d0*y1 - y0 + ay * dtau**2
     
			if(iunit.gt.0) then
				dA = dArea(x0, x1, y0, y1)
				write(iunit, *)
     & 				tau,
     & 				x1,
     & 				y1,
     & 				rho,
     &					dA,
     &					dA / dtau,
     & 				energia(dtau, x0, x1, x2, y0, y1, y2)
			end if
			
			! Próximo passo
			x0     = x1
			y0     = y1
			x1     = x2
			y1     = y2
			theta1 = theta2
			tau    = tau + dtau
			theta  = theta + abs(dtheta)
			n_voltas = int(theta / (2.0d0*pi))
		end do
		
		! Análise da simulação (órbita fechada ou não)
		if(n_voltas.eq.n_voltas_maximo) then
			elipse_fechou = 1
			elipse_e      = (rhomax - rhomin) / (rhomax + rhomin)
			elipse_a      = 1.0d0/2.0d0 * (rhomax + rhomin)
			periodo       = tau / dble(n_voltas)
			razao_kepler  = periodo**2 / elipse_a**3
		else
			elipse_fechou = 0
			elipse_e      = 0.0d0
			elipse_a      = 0.0d0
			periodo       = 0.0d0
			razao_kepler  = 0.0d0
		end if
		
		! Retornar os resultados
		resultados(1) = dble(n_voltas)
		resultados(2) = dble(n_voltas_maximo)
		resultados(3) = dble(elipse_fechou)
		resultados(4) = elipse_e
		resultados(5) = elipse_a
		resultados(6) = periodo
		resultados(7) = razao_kepler
	return
	end


	! ================================================================
	! FUNÇÕES E SUBROTINAS AUXILIARES
	! ================================================================
	
	!-----------------------------------------------------------------
	! Subrotina para o cálculo da aceleração em cada passo
	! 	ax = -x/rho**3
	! 	ay = -y/rho**3
	!-----------------------------------------------------------------
	subroutine aceleracao(x, y, ax, ay)
		implicit none
		double precision x, y, ax, ay
		
		double precision rho
		
		rho = sqrt(x**2 + y**2)
		ax  = -x / rho**3
		ay  = -y / rho**3
	return
	end

	double precision function norm_theta(theta)
		implicit none
		double precision theta
		
		double precision pi
		parameter(pi = acos(-1.0d0))
		
		if(theta.lt.-pi) then
			norm_theta = theta + 2.0d0*pi
		else if(theta.gt.pi) then
			norm_theta = theta - 2.0d0*pi
		else
			norm_theta = theta
		end if
	return
	end

	!-----------------------------------------------------------------
	! Função para o cálculo da área infinitesimal dA
	!	a partir do produto vetorial
	!-----------------------------------------------------------------
	double precision function dArea(x0, x1, y0, y1)
		implicit none
		double precision x0, x1, y0, y1
		dArea = 1.0d0/2.0d0 * abs(x0*y1 - x1*y0)
	return
	end

	!-----------------------------------------------------------------
	! Função para o cálculo da energia
	! 	E = 1/2 * v**2 - 1/rho
	! No método de Verlet,
	! 	vx = (x2 - x0) / 2*dtau
	! 	vy = (y2 - y0) / 2*dtau
	!-----------------------------------------------------------------
	double precision function energia(dtau, x0, x1, x2, y0, y1, y2)
		implicit none
		double precision dtau, x0, x1, x2, y0, y1, y2
		
		double precision rho, v, vx, vy
		
		vx  = (x2 - x0) / (2.0d0 * dtau)
		vy  = (y2 - y0) / (2.0d0 * dtau)
		
		rho = sqrt(x1**2 + y1**2)
		v   = sqrt(vx**2 + vy**2)

		energia = 0.5d0*v**2 - 1.0d0/rho
	return
	end

