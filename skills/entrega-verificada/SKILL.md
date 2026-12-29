---
name: entrega-verificada
description: Usar antes de declarar concluída qualquer alteração de código não trivial. Define o contrato, testa e manda subagentes refutar o resultado.
---
# Entrega verificada

1. CONTRATO: antes de implementar, escreve requisitos verificáveis, o que fica fora, invariantes
   e a carga esperada. Se faltar um dado que muda o desenho, pergunta.
2. TESTES: escreve primeiro os testes que falham sem a alteração. Inclui erros e limites.
3. IMPLEMENTA a alteração mínima que cumpre o contrato.
4. EVIDÊNCIA: corre testes, lint e build do projeto. Guarda os comandos e a saída.
5. REFUTAÇÃO: lança em paralelo só os subagentes pedidos. Com "entrega completa" ou "verificação
   completa", lança os cinco: refutador-correcao, refutador-testes, refutador-escala,
   refutador-seguranca e refutador-limpeza. Passa a cada um só o contrato e o diff, sem a tua explicação.
6. RECONCILIA: confirma cada achado com um teste ou leitura do código. Classifica como
   confirmado, refutado (com prova) ou por verificar. Não decidas por maioria.
7. CORRIGE os confirmados, cada um com um teste de regressão. Repete os passos 4 a 6.
   Máximo de 3 ciclos; o que sobrar vai para o relatório.
8. LIMPEZA: nos ficheiros alterados, remove código morto, código comentado, debug e temporários.
   Não escrevas comentários; mantém apenas cabeçalhos de licença e diretivas de ferramentas.
   Se um porquê não for evidente pelos nomes, regista-o na documentação. Não limpes código fora do âmbito.
   Volta a correr testes e lint.
9. DOCUMENTAÇÃO (sempre): atualiza o README ou docs/ com o que mudou e como usar; decisões de
   arquitetura em docs/adr/; acrescenta uma entrada ao CHANGELOG.md. Nunca incluas segredos.
10. RELATÓRIO: requisitos e respetivos testes, comandos corridos, achados e destino de cada um,
   e o que NÃO foi verificado. Nunca digas que passou algo que não correste.

Em alterações triviais (texto, formatação), salta os passos 5 a 7. A documentação e o relatório fazem-se sempre.
