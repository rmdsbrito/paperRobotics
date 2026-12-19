Conceito:

Aproveitando uma das ideias do enunciado, a minha ideia era projetar um sistema de 3 robôs aéreos para a Lua. O objetivo seria estes ficarem numa estrutura em triângulo em cima do astronauta/rover de forma a mapear a superficie da Lua. As aplicações de um data set deste género são absolutamente infindáveis.


Papers:

Diferença entre problemas de controlo de posição de diferentes agentes:
https://www.sciencedirect.com/science/article/pii/S0005109814004038#s000005

Controlo de formação:
https://ieeexplore.ieee.org/abstract/document/1545539
tem imagens para grupos de 3 rovers





Tópicos para o paper:

ideias random:
- Escolha da câmera: Provavelemente a melhor escolha é uma Câmera não RGB  (visto que a Lua é cinzentona monstra) com um sensor de profundidade. um sistema estereo requeriria calibração com dados reais
- Na Lua, as sombras são muito duras e escuras (não há atmosfera a espalhar a luz). Uma câmara RGB vê mal as crateras nas zonas de sombra, enquanto um sensor de profundidade não depende da luz visível. Isto é o teu argumento científico para a escolha dos sensores, e justifica a Lua como cenário.

- **Conceito:**
	-  Aproveitando algumas ideias do enunciado, o paper irá consistir em apresentar a ideia de um robô voador que se mantém nas próximidades de um astronauta e averigua se existem buracos na sua próximidade. Em caso positivo, o astronauta deve receber um alerta. Pode ser sonoro ou vísual. 

- **Temas a serem discutidos:**
	- Tipo de sensores utilizados: Porquê câmera? Sensor de depth? LiDAR, time-of-flight, estéreo (porquê descartar?)
	- Menção breve sobre o tipo de propulsão
	- Como segue o astronauta? Mecânismos de Controlo?
	- Como é que o aviso chega ao astronauta?
	- Simulação

- **Trabalho Futuro:**
	- O robô pode mover-se à frente do astronauta e detetar se existem buracos na superfície lunar em vez de estar junto
	- O robô pode mapear a superfície lunar
	- Pode ter implementada luz própria: https://www.janss.kr/archive/view_article?pid=jass-42-4-97