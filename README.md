# Glove App

## Descrição
O Glove é um aplicativo desenvolvido em Flutter que tem como objetivo gerenciar serviços de forma prática e eficiente. Ele oferece uma interface amigável para visualizar, adicionar e gerenciar serviços.

## 🚀 Funcionalidades

- **Cadastro de Serviços**  
  - O usuário pode registrar múltiplos serviços (útil para quem trabalha fazendo luva para mais de uma fabrica).  
  - Cada serviço tem seus ganhos diários e mensais armazenados separadamente.  

- **Gestão de Ganhos**  
  - Exibe os ganhos **diários e mensais** de cada serviço.  
  - No final de cada mês, o usuário tem uma visão clara do rendimento bruto acumulado.  

- **Controle de Fechamento Mensal**  
  - O usuário define a **data de fechamento do mês**.  
  - Quando essa data chega:
    - O app encerra automaticamente a contagem do mês atual.  
    - Armazena os ganhos em um **histórico organizado por mês/ano**.  
    - Inicia a contagem de um novo mês automaticamente.  

- **Histórico Mensal**  
  - Através de um **dropdown**, o usuário pode navegar entre todos os meses já registrados.  
  - Permite visualizar facilmente os ganhos de qualquer período passado.  

## 🛠️ Tecnologias

- **SQLite** → Gerenciamento local dos dados (serviços, ganhos e histórico).  
- **Framework Mobile (Flutter)** → Interface simples e acessível.

## 🎯 Público-alvo

Este app é pensado especialmente para **funcionários de fábricas de luvas que trabalham em casa**, mas pode ser adaptado para qualquer trabalhador que deseja controlar seus ganhos mensais e diários de forma independente.  

## 📂 Estrutura de Dados

Cada serviço cadastrado armazena:  
- Nome do serviço/fábrica.  
- Ganhos diários.  
- Ganhos mensais.  
- Data de fechamento do mês.  
- Histórico de meses passados.  


## Estrutura do Projeto
O projeto está organizado da seguinte forma:
- **helpers**: Contém utilitários como o SQLite Helper para gerenciar o banco de dados local.
- **pages**: Contém as páginas principais do aplicativo, como a lista de serviços e a tela de gerenciamento de serviços.
  - **providers**: Gerencia o estado e a lógica de negócios do aplicativo.
  - **widgets**: Componentes reutilizáveis, como campos de texto personalizados e barras de navegação.