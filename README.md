# Q-Flow - Sistema de Triagem para Emergência

## Instalação do Flutter

1. **Baixe o Flutter SDK:**
   - Acesse: https://docs.flutter.dev/get-started/install/windows
   - Baixe o arquivo ZIP do Flutter SDK

2. **Extraia e configure:**
   - Extraia para `C:\flutter`
   - Adicione `C:\flutter\bin` ao PATH do sistema

3. **Verifique a instalação:**
   ```cmd
   flutter doctor
   ```

## Como executar o projeto

1. **Instale as dependências:**
   ```cmd
   flutter pub get
   ```

2. **Execute o app:**
   ```cmd
   flutter run
   ```

## Estrutura do App

- **Tela 1**: Entrada - Cadastro do nome do paciente
- **Tela 2**: Triagem - 3 perguntas para classificar prioridade
- **Tela 3**: Fila - Visualização ordenada para enfermeiros

## Sistema de Prioridades

- 🔴 CRÍTICO (5) - Atendimento imediato
- 🟠 URGENTE (4) - Atendimento prioritário
- 🟡 MODERADO (3) - Atendimento em breve
- 🔵 BAIXO (2) - Pode aguardar
- 🟢 NORMAL (1) - Atendimento normal