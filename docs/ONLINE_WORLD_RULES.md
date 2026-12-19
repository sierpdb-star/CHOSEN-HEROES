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

## 10. Primeiro teste e escala da guerra

- A primeira versão de teste será solo: um jogador humano controlará um dos cinco escolhidos e quatro companheiros serão aliados controlados pela IA.
- O cenário de teste representa os sete reinos completos: 7 × 4.000 = **28.000 soldados**, além dos sete chefes e do Poderoso Chefão.
- Não se deve instanciar 28.000 NPCs simultaneamente no aparelho. O mundo representa essa população por dados persistentes, tropas por região, grupos de batalha e simulação escalonada; somente os combatentes relevantes para a área ativa são carregados.
- Depois que a campanha dos cinco estiver concluída, novos jogadores poderão entrar pelo lado invasor. Essa entrada não concede poderes especiais automaticamente.

## 11. Jornada de um novo jogador invasor

- O jogador começa sem superpoderes, recebe uma introdução à história e conhece o conflito pelo lado dos invasores.
- Começa enfrentando soldados negros e precisa conquistar sua primeira armadura pessoal por mérito na jornada.
- Seu primeiro grande objetivo é alcançar a patente bronze.
- Para evoluir, recebe missões, explora regiões, procura ingredientes raros, encontra armas e enfrenta guerreiros de patente compatível.
- Pode aceitar e propor desafios, formar alianças e disputar posições de comando conforme as regras de patente.
- O jogo também oferece missões para caçar e derrotar os cinco escolhidos. Essas missões não garantem vitória: os cinco continuam evoluindo e são adversários perigosos.

## 12. Pedra Filosofal, vida extra e raridade

- Ingredientes necessários à Pedra Filosofal devem ser realmente raros, distribuídos por exploração, guardiões, desafios e regiões perigosas. Não devem ser entregues em sequência fácil nem vendidos como pedra pronta.
- Cada Pedra Filosofal completa pode fornecer uma reserva adicional de vida/energia da pedra. Exemplo de balanceamento: dez pedras acumuladas representam dez reservas de duração, além da vida normal do personagem.
- A vida da pedra se consome durante seu uso conforme as regras já definidas para a Pedra; não deve ser confundida com a vida normal do guerreiro.
- O número de pedras não pode tornar a patente automática: a promoção ainda exige objetivos, combate, mérito e os requisitos do sistema de patentes.

## 13. Arsenal explorável

Armas devem aparecer espalhadas pelo mundo, em baús, ruínas, fortalezas, cavernas, recompensas e áreas secretas. Categorias iniciais previstas:
- Espadas e lâminas curtas.
- Machados.
- Lanças.
- Facas.
- Correntes.
- Outras armas de combate que possam ser adicionadas com estilos, alcance, velocidade, peso e técnicas próprios.

Armas não devem ser apenas cosméticas: cada classe precisa ter vantagens, limitações e animações/combos adequados. O balanceamento deve impedir que uma arma rara torne o jogador invencível.

## 14. Missões dinâmicas contra os cinco

- Os jogadores invasores podem receber objetivos de rastrear, localizar, interceptar ou derrotar os cinco heróis.
- As missões variam conforme o progresso da campanha, a localização conhecida dos heróis e o estado político dos reinos.
- O servidor valida a conclusão; derrotar um herói em uma missão não deve apagar o progresso narrativo dos cinco nem encerrar a campanha sem uma regra explícita.

## 15. Estado de implementação

O arquivo `scripts/online_world_rules.gd` registra constantes e funções de validação iniciais. A implementação de rede, backend persistente, autenticação, chat, salas e servidores de jogo ainda precisa ser construída e testada. A campanha local existente deve continuar funcionando enquanto essa base é desenvolvida.
