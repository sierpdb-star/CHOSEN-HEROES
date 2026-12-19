# CHOSEN HEROES — Regras do mundo online persistente

Este documento registra a visão de mundo definida para o RPG. É a especificação inicial para orientar a implementação multiplayer; **não significa que os servidores, contas, chat ou sincronização já estejam ativos**.

## 1. Estrutura inicial do império

- Existem **sete reinos iniciais**, cada um com seu próprio chefe.
- Cada chefe comanda **4.000 soldados**: 1.000 negros, 1.000 bronzes, 1.000 pratas e 1.000 ouros.
- Existe um **Poderoso Chefão**, o oitavo trono, que domina os sete reinos e acompanha guerras, alianças, trocas de chefes e fundações de novos reinos.
- O oitavo trono também pode mudar de ocupante conforme as regras futuras de disputa.
- Os reinos são persistentes: os acontecimentos continuam registrados mesmo quando os jogadores estão offline.

## 2. Patentes e promoção

Ordem das patentes: **Negro → Bronze → Prata → Ouro → Chefe**.

- A população-alvo de cada patente por reino é de 1.000 soldados.
- A cada grupo de 250 soldados de uma patente, pode surgir uma promoção para a patente imediatamente superior.
- As vagas liberadas na patente inferior podem receber novos jogadores.
- A promoção e a ocupação de vagas devem ser processadas pelo servidor autoritativo, nunca apenas pelo aparelho do jogador.
- Cada reino mantém o limite de 4.000 soldados sob seu chefe.

## 3. Fundação e expansão de reinos

- Um chefe pode escolher um guerreiro para fundar um novo reino.
- A expedição inicial é formada por **um fundador e 999 soldados**.
- O novo reino passa a ter identidade, território, liderança e população próprios.
- A expansão não pode permitir que um chefe acumule mais de 4.000 soldados no mesmo reino.
- Reinos podem se encontrar, formar alianças, entrar em conflito e disputar territórios.
- O império pode crescer para os reinos 8, 9, 10 e seguintes.

## 4. Missão dos cinco escolhidos

Os cinco protagonistas precisam:
- Descobrir expedições que estejam preparando a fundação de novos reinos.
- Impedir ou interromper essas fundações.
- Enfrentar chefes, exércitos e alianças.
- Desmontar a hierarquia militar inimiga e fazer os invasores retornarem à primeira patente.
- Continuar evoluindo, porque os jogadores do lado invasor também evoluem e criam novas estratégias.

Os jogadores invasores têm jornadas próprias. Não são apenas inimigos controlados pela inteligência artificial: podem explorar, conquistar, defender, negociar, fazer alianças e cruzar o caminho dos cinco heróis.

## 5. Alianças

- Uma aliança precisa ter obrigatoriamente um líder.
- Chefes que entram numa aliança deixam de ocupar simultaneamente seus tronos individuais e retornam à patente ouro, conforme a regra definida.
- A liderança da aliança pode ser disputada por desafio.
- A aliança não elimina conflitos internos nem a possibilidade de traições e mudanças de liderança.

## 6. Desafios e duelos pelo comando

- O desafiado tem 12 horas reais para responder, mesmo estando offline.
- Se aceitar, os dois jogadores combinam data e horário. O jogo mostra o horário convertido para o fuso local de cada participante.
- Em duelo aceito, ficam bloqueados superpoderes, poderes de armadura e poderes da Pedra Filosofal. São permitidos socos, chutes, esquivas, defesas e ataques normais de espada.
- Se o desafio for recusado ou não houver resposta no prazo, o duelo segue automaticamente. Nesse caso, o desafiante recebe direito aos superpoderes e o desafiado não.
- Se o duelo automático começar e apenas um jogador comparecer, o presente vence sozinho. Quando o ausente voltar, encontra o resultado registrado e sua patente rebaixada para negro.
- O resultado e a transferência do comando são gravados no servidor, não no dispositivo local.
- O valor de entrada do desafio deve ser igual para os dois lados e pode ser pago com moedas ou ingredientes válidos da Pedra Filosofal, conforme tabela de valores do jogo.

## 7. Arquitetura técnica prevista

Para suportar esse mundo com segurança:
- O servidor será a autoridade sobre patentes, moedas, ingredientes, desafios, resultados, população e propriedade dos territórios.
- Salas privadas com código permitirão que até cinco amigos joguem juntos sem interferência de outros grupos.
- Mundos/instâncias separados manterão jornadas independentes; encontros entre mundos ocorrerão por eventos e regiões compartilhadas controladas pelo servidor.
- Chat, convites, alianças, notificações de desafio e fusos horários serão serviços online.
- O estado persistente será salvo no backend para que o mundo continue evoluindo offline.
- A primeira versão pode começar com salas de até cinco jogadores, mas os dados e regras devem nascer preparados para expansão.

## 8. Proteções contra abuso

- Nenhum cliente pode declarar sozinho que venceu um duelo, promoveu um soldado, abriu um reino ou tomou um trono.
- Desafios, prazos, pagamentos e ausências usam relógio do servidor.
- Desconexões causadas por falha comprovada do serviço precisam de tratamento próprio, para não punir jogadores por instabilidade da plataforma.
- Limites de população e recompensas devem ser validados atomicamente para impedir duplicação de soldados, itens ou moedas.

## 9. Estado de implementação

O arquivo `scripts/online_world_rules.gd` registra constantes e funções de validação iniciais. A implementação de rede, backend persistente, autenticação, chat, salas e servidores de jogo ainda precisa ser construída e testada. A campanha local existente deve continuar funcionando enquanto essa base é desenvolvida.
