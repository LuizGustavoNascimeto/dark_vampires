# Dreamveil

Dreamveil é um jogo de ação em 2D, visto de cima, inspirado em Dark Souls. O combate pede leitura, comprometimento e controle de stamina: cada golpe e cada esquiva gastam fôlego, e errar o tempo custa vida.

Você controla um cavaleiro com espada e escudo. A fase jogável hoje é uma área de teste, com um esqueleto, um boneco de treino, armadilhas e amuletos espalhados pelo chão.

## Como se joga

A vida e a stamina ficam na tela. A stamina cai ao atacar e ao esquivar, e só volta a encher depois de um instante sem gastá-la.

O ataque segue a direção em que o cavaleiro está olhando. Ele trava o movimento durante o balanço, e a espada só fere em alguns quadros da animação. Um mesmo golpe não acerta o mesmo alvo duas vezes.

A esquiva muda conforme o movimento. Andando, o cavaleiro rola para a frente. Parado, ele recua. Nos dois casos fica invulnerável por um momento. Depois de levar dano também há uma janela curta em que o próximo golpe não entra.

A cura é uma animação. Ela devolve uma parte da vida no fim do gesto, e o cavaleiro fica parado enquanto ela acontece.

Itens no chão mostram a opção de pegar quando o cavaleiro chega perto. No inventário dá para ver o que foi coletado e equipar um amuleto. O jogo pausa com o inventário aberto. Só um amuleto fica ativo por vez.

## Amuletos

**Cloranth's Shield.** O escudo alivia o peso da armadura. A stamina volta mais rápido.

**Berserk Plate.** Uma placa que pede sangue. Quanto menor a vida, mais forte fica o golpe, até o dobro de dano à beira da morte.

## O que existe na área de teste

O esqueleto percebe o cavaleiro, se aproxima e golpeia com um atraso antes do acerto. Entre um ataque e outro ele espera, e logo depois do golpe fica parado por um instante. Se estiver perto o bastante e ainda nessa espera, não continua andando. Ele toma dano, mostra o número do golpe e, ao morrer, volta ao ponto em que foi colocado na fase.

O boneco de treino só existe para receber golpes. O tacape com espinhos gira no lugar e fere quem encostar.

## Controles

| Ação | Tecla |
| --- | --- |
| Mover | W A S D |
| Atacar | K ou clique esquerdo |
| Esquivar | Espaço |
| Curar | F |
| Pegar item | E |
| Inventário | Tab |
| Fechar inventário | Esc |
| Abas do inventário | Q e E |

## Como abrir

O projeto usa Godot 4.7. Abra a pasta no editor e rode a cena principal, `test_level`.
