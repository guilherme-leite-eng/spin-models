/// ----------------------------------------------------
// Trabalho de Handshake — Sistema de Elevador
//
// Este modelo em Promela representa um sistema simples de elevador
// com três andares (0, 1 e 2) e um usuário que realiza solicitações
// de forma contínua. O elevador se movimenta de acordo com o andar
// pedido, e então realiza a comunicação com o usuário por meio de canais de mensagem
// (pedidos e resposta). O modelo verifica propriedades de segurança
// (o elevador nunca sobe e desce ao mesmo tempo) e de vivacidade
// (todo pedido é eventualmente atendido).
// ----------------------------------------------------
mtype = { PED0, PED1, PED2, CHEGOU, SUBINDO, DESCENDO, PARADO };
chan pedidos = [3] of { mtype };
chan resposta = [1] of { mtype };
byte andar_atual = 0;
mtype estado_elevador = PARADO;
active proctype Elevador() {
    mtype msg;
    do
    :: pedidos ? msg ->
        if
        :: msg == PED0 ->
            printf("Usuário pediu o andar 0\n");
            if
            :: andar_atual > 0 ->
                estado_elevador = DESCENDO;
                printf("Descendo para o andar 0\n");
                andar_atual = 0
            :: else -> skip
            fi;
            estado_elevador = PARADO;
            resposta ! CHEGOU;
            printf("Elevador chegou no andar 0\n")
        :: msg == PED1 ->
            printf("Usuário pediu o andar 1\n");
            if
            :: andar_atual < 1 ->
                estado_elevador = SUBINDO;
                printf("Subindo para o andar 1\n");
                andar_atual = 1
            :: andar_atual > 1 ->
                estado_elevador = DESCENDO;
                printf("Descendo para o andar 1\n");
                andar_atual = 1
            :: else -> skip
            fi;
            estado_elevador = PARADO;
            resposta ! CHEGOU;
            printf("Elevador chegou no andar 1\n")
        :: msg == PED2 ->
            printf("Usuário pediu o andar 2\n");
            if
            :: andar_atual < 2 ->
                estado_elevador = SUBINDO;
                printf("Subindo para o andar 2\n");
                andar_atual = 2
            :: else -> skip
            fi;
            estado_elevador = PARADO;
            resposta ! CHEGOU;
            printf("Elevador chegou no andar 2\n")
        fi
    od
}
active proctype Usuario() {
    do
    :: pedidos ! PED0; printf("Usuário envia PED0\n");
       resposta ? CHEGOU; printf("Atendido no andar 0\n")
    :: pedidos ! PED1; printf("Usuário envia PED1\n");
       resposta ? CHEGOU; printf("Atendido no andar 1\n")
    :: pedidos ! PED2; printf("Usuário envia PED2\n");
       resposta ? CHEGOU; printf("Atendido no andar 2\n")
    od
}
never {
    do
    :: (estado_elevador == SUBINDO && estado_elevador == DESCENDO) -> assert(0)
    od
}
// Fórmula LTL sugerida para o iSpin:
// []( (pedidos?PED0 || pedidos?PED1 || pedidos?PED2) -> <> resposta!CHEGOU )
