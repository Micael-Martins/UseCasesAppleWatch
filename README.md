# UseCasesAppleWatch

Este repositório é um espaço de experimentação e laboratório focado em testes de integração com o `HealthKit` no watchOS. O objetivo principal aqui não é ser um aplicativo completo, mas sim isolar e documentar testes de diferentes abordagens para capturar a frequência cardíaca (BPM) do usuário usando os sensores do Apple Watch.

Atualmente, o repositório contém arquivos soltos que funcionam como provas de conceito (PoCs) para leitura de dados biométricos:

## Experimentos de Captura de BPM

*   **`HealthWorkout.swift` (Funcionando ✅)**
    Esta abordagem utiliza o gerenciamento de uma sessão de exercício (`HKWorkoutSession` e `HKLiveWorkoutBuilder`). Ao registrar o monitoramento como um treino ativo, o Apple Watch aumenta a frequência de leitura dos sensores, permitindo capturar os batimentos cardíacos de forma contínua e confiável em segundo plano. Esta implementação cumpre o papel e está rodando como esperado.

*   **`BpmTracker.swift` (Não funcional / WIP 🚧)**
    Uma tentativa paralela de monitorar os batimentos cardíacos de forma independente. Atualmente, a lógica deste arquivo não funciona como o esperado devido às limitações e comportamentos do sistema ao tentar ler os sensores fora do escopo de um treino ativo, mas foi mantido no repositório como registro do estudo e das tentativas.

## Configurações Base
Apesar de serem arquivos separados, o repositório contém a infraestrutura básica para que esses testes rodem no Xcode:
*   **`.entitlements`**: Configurado com as chaves necessárias para autorizar o uso de sensores de saúde e execução em Background (essencial para o `HealthWorkout.swift`).
*   **`Info.plist`**: Contém as descrições de uso de privacidade, requisito obrigatório da Apple para solicitar acesso ao `HealthKit`.

---
*Nota: Este projeto é estritamente voltado para pesquisa e desenvolvimento (P&D) das APIs nativas do watchOS.*
