# Refactoring Plan: Simplificação de Lógica

## Objetivos
- Manter funcionalidade existente e design visual
- Reduzir complexidade ciclomática
- Melhorar separação de preocupações
- Otimizar atualizações de estado
- Centralizar lógica repetitiva

## Diagrama de Arquitetura Atual vs Proposta
```mermaid
graph TD
    subgraph Current Architecture
        A[ListaServicos] --> B[FutureBuilder]
        A --> C[SQLiteHelper]
        B --> D[Provider]
        A --> E[Dialog Handlers]
        F[Servico] --> G[Date Calculations]
    end
    
    subgraph Proposed Architecture
        H[ListaServicos] --> I[ServicoBloc]
        I --> J[SQLiteService]
        I --> K[ServicoProvider]
        L[Servico] --> M[DateService]
        N[Shared] --> O[ValidationUtils]
    end
```

## Plano de Refatoração

### 1. Centralizar Lógica de Banco de Dados (SQLiteService)
```dart
class SQLiteService {
  static final _instance = SQLiteService._internal();
  factory SQLiteService() => _instance;
  
  Future<List<Map<String, dynamic>>> getServices() async { ... }
  Future<void> saveService(Map<String, dynamic> service) async { ... }
  // Outros métodos centralizados
}
```

### 2. Criar Serviço de Data (DateService)
```dart
class DateService {
  static String formatDate(DateTime date) { ... }
  static DateTime parseDate(String dateString) { ... }
  static String calculateVirada(int diaVrMes) { ... }
}
```

### 3. Refatorar Provider (ServicosProvider)
- Remover lógica de cálculo de ganhos
- Usar padrão Observer para atualizações

### 4. Componentes UI Reutilizáveis
```dart
class ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;
  const ServiceCard({super.key, required this.service});
  
  @override
  Widget build(BuildContext context) {
    // Implementação simplificada
  }
}
```

### 5. Validação Centralizada
```dart
class ValidationUtils {
  static bool isValidDate(String date) { ... }
  static bool isNumeric(String value) { ... }
}
```

### 6. Fluxo de Dados Simplificado
```mermaid
sequenceDiagram
    ListaServicos->>SQLiteService: getServices()
    SQLiteService->>ListaServicos: List<Service>
    ListaServicos->>ServicoCard: Render services
    ServicoCard->>ServicosProvider: Update on interaction
```

## Benefícios Esperados
- Redução de 30% em linhas de código
- Melhoria na manutenibilidade
- Performance melhorada com menos rebuilds
- Código mais testável

## Próximos Passos
1. Implementar refatoração em modo Code
2. Realizar testes de regressão
3. Validar performance