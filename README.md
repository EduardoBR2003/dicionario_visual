# Dicionário Visual: aplicativo móvel multiplataforma para aprendizagem de vocabulário em inglês com apoio de imagens

> Projeto final da disciplina de **Programação Avançada II**
>
> **Autor:** Eduardo Rodrigues da Silva · **Professor:** Junio Cesar de Lima · **Instituição:** Instituto Federal Goiano (IF Goiano) – Campus Urutaí · **Ano:** 2026

---

## Resumo

Este trabalho apresenta o desenvolvimento do **Dicionário Visual**, um aplicativo móvel criado com o *framework* Flutter que integra duas APIs REST públicas: a Free Dictionary API, que fornece definições, fonética, exemplos e áudio de pronúncia de palavras em inglês, e a Pixabay API, que fornece imagens relacionadas a cada termo. O aplicativo permite ao usuário montar um vocabulário pessoal por meio de operações de CRUD (criação, leitura, atualização e exclusão), armazenadas na nuvem com Firebase Authentication e Cloud Firestore para quem cria uma conta ou localmente com SQLite no modo visitante. A solução adota a arquitetura MVVM (*Model-View-ViewModel*) com o padrão *Repository* e usa Provider para gerenciar o estado. Também aplica navegação por abas (inferiores, superiores e lateral), listas dinâmicas e formulários com validação. Como resultado, obteve-se um aplicativo funcional, com 20 testes automatizados aprovados, que aplica de forma integrada os conteúdos da disciplina.

**Palavras-chave:** Flutter. MVVM. API REST. Firebase. Aprendizagem de vocabulário.

---

## Sumário

1. [Introdução](#1-introdução)
2. [Objetivos](#2-objetivos)
3. [Justificativa](#3-justificativa)
4. [Referencial teórico](#4-referencial-teórico)
5. [Metodologia](#5-metodologia)
6. [Requisitos](#6-requisitos)
7. [Arquitetura e modelagem](#7-arquitetura-e-modelagem)
8. [Resultados](#8-resultados)
9. [Testes](#9-testes)
10. [Como executar](#10-como-executar)
11. [Limitações e trabalhos futuros](#11-limitações-e-trabalhos-futuros)
12. [Conclusão](#12-conclusão)
13. [Referências](#referências)

---

## 1. Introdução

A aquisição de vocabulário é uma das etapas centrais no aprendizado de uma língua estrangeira. Segundo a teoria da codificação dual de Paivio (1986), informações apresentadas ao mesmo tempo de forma verbal e visual tendem a ser lembradas com mais facilidade do que as apresentadas por um único canal. Mesmo assim, os dicionários *on-line* tradicionais apresentam apenas texto e não permitem que o estudante organize e acompanhe o próprio progresso.

Os dispositivos móveis oferecem um meio acessível para o estudo contínuo. Por sua vez, *frameworks* multiplataforma como o Flutter permitem desenvolver para Android, iOS e Web a partir de um único código-fonte.

**Problema:** como desenvolver um aplicativo móvel que associe definições de palavras a imagens e permita ao estudante gerenciar o próprio vocabulário, aplicando boas práticas de arquitetura de software?

## 2. Objetivos

### 2.1 Objetivo geral

Desenvolver um aplicativo móvel em Flutter que consuma APIs REST de dicionário e de imagens e permita ao usuário gerenciar um vocabulário pessoal por meio de operações de CRUD.

### 2.2 Objetivos específicos

- Consumir a Free Dictionary API e a Pixabay API com o pacote `http`, tratando erros de rede e respostas vazias.
- Implementar o CRUD de palavras salvas com dois mecanismos de persistência: Cloud Firestore (usuário autenticado) e SQLite (modo visitante).
- Estruturar o código segundo a arquitetura MVVM com o padrão *Repository*.
- Gerenciar e compartilhar o estado entre telas com o pacote Provider.
- Aplicar navegação por abas inferiores, abas superiores e menu lateral, além de rotas nomeadas com passagem e retorno de parâmetros.
- Validar todas as entradas do usuário com `Form` e `TextFormField`.
- Verificar o funcionamento com testes automatizados de unidade.

## 3. Justificativa

O projeto reúne em uma única aplicação os conteúdos trabalhados na disciplina e resolve um problema real de estudantes de inglês. A escolha de APIs gratuitas permite que qualquer pessoa reproduza o trabalho. O modo visitante garante que o aplicativo funcione sem cadastro. O modo com conta mostra a sincronização na nuvem e a autenticação de usuários, recursos comuns em aplicativos comerciais.

## 4. Referencial teórico

### 4.1 Flutter e Dart

O Flutter é um *kit* de desenvolvimento de interfaces de código aberto mantido pelo Google. Ele usa a linguagem Dart e um motor de renderização próprio para gerar aplicativos nativos para várias plataformas a partir de uma única base de código (FLUTTER, 2026). A interface é composta por *widgets*, classificados como `StatelessWidget` (sem estado mutável) ou `StatefulWidget` (com estado mantido em um objeto `State`).

### 4.2 Gerenciamento de estado com Provider

O Provider é um pacote que encapsula o `InheritedWidget` para disponibilizar objetos à árvore de *widgets* de forma simples (PROVIDER, 2026). Combinado com `ChangeNotifier`, permite que as *views* sejam reconstruídas automaticamente quando o estado muda, por meio de `context.watch`, `context.select` e `Consumer`.

### 4.3 Arquitetura MVVM e padrão Repository

O padrão *Model-View-ViewModel* separa a interface (*View*), a lógica de apresentação e o estado (*ViewModel*) e os dados (*Model*) (MICROSOFT, 2024). O padrão *Repository* (FOWLER, 2002) abstrai a origem dos dados atrás de uma interface. Isso permite trocar a implementação, por exemplo de Firestore para SQLite, sem alterar o *ViewModel*. Essa abordagem é recomendada no guia oficial de arquitetura do Flutter (FLUTTER, 2026).

### 4.4 APIs REST

*Representational State Transfer* (REST) é um estilo arquitetural para sistemas distribuídos baseado em recursos identificados por URIs e manipulados por métodos HTTP padronizados (FIELDING, 2000). Neste projeto as APIs externas são consumidas com o método GET.

### 4.5 Persistência: Firebase e SQLite

O Cloud Firestore é um banco de dados NoSQL orientado a documentos e hospedado na nuvem. O Firebase Authentication oferece autenticação por e-mail e senha (FIREBASE, 2026). Para o modo *off-line* foi usado o SQLite, por meio do pacote `sqflite`, um banco relacional embarcado no dispositivo.

## 5. Metodologia

### 5.1 Tipo de pesquisa

Trata-se de uma **pesquisa aplicada**, de abordagem **qualitativa** e caráter **exploratório**, que resulta no desenvolvimento de um artefato de software (GIL, 2017).

### 5.2 Etapas de desenvolvimento

O desenvolvimento seguiu um processo iterativo e incremental:

1. **Levantamento e análise de APIs:** foram avaliadas APIs de dicionário (Free Dictionary, Wiktionary, Merriam-Webster) e de imagens (Unsplash, Pexels, Pixabay) quanto a custo, necessidade de chave, limites de uso e termos de licença. Constatou-se que nenhuma delas permite escrita (CRUD), o que levou à adoção do Firebase e do SQLite para persistir os dados do usuário.
2. **Especificação de requisitos:** foram definidos requisitos funcionais e não funcionais (Seção 6).
3. **Modelagem:** foram elaborados o diagrama de casos de uso, o diagrama de classes e o diagrama de sequência (Seção 7).
4. **Implementação:** o desenvolvimento seguiu de baixo para cima, na ordem *models* → *services* → *repositories* → *viewmodels* → *views*.
5. **Verificação:** foram escritos testes de unidade, feita a análise estática com `flutter analyze` e realizados testes manuais em emulador Android.

### 5.3 Ferramentas e tecnologias

| Categoria | Tecnologia |
|---|---|
| Linguagem / *framework* | Dart 3, Flutter 3 |
| Estado | `provider` |
| Rede | `http` |
| Nuvem | `firebase_core`, `firebase_auth`, `cloud_firestore` |
| Persistência local | `sqflite`, `shared_preferences` |
| Mídia | `cached_network_image`, `audioplayers` |
| Utilidades | `uuid`, `path`, `flutter_dotenv` |
| APIs externas | Free Dictionary API, Pixabay API |
| Ambiente | Visual Studio Code / Android Studio, emulador Android |

### 5.4 Escolha das APIs

| API | Chave | Limite | Motivo |
|---|---|---|---|
| Free Dictionary API | Não | Uso justo | Gratuita, traz fonética, áudio, exemplos e sinônimos |
| Pixabay API | Sim (gratuita) | 100 req/60 s | Limite generoso e cadastro simples. Exige cache de 24 h, atendido pelo app |
| ~~Unsplash API~~ | Sim | 50 req/h (modo demo) | Descartada pelo limite baixo e pelas regras de atribuição mais rígidas |

## 6. Requisitos

### 6.1 Requisitos funcionais

| ID | Descrição |
|---|---|
| RF01 | O sistema deve permitir criar conta com nome, e-mail e senha. |
| RF02 | O sistema deve permitir entrar com e-mail e senha. |
| RF03 | O sistema deve permitir o uso como visitante, sem cadastro. |
| RF04 | O sistema deve buscar a definição, a fonética, os exemplos e os sinônimos de uma palavra em inglês. |
| RF05 | O sistema deve exibir imagens relacionadas à palavra pesquisada. |
| RF06 | O sistema deve reproduzir o áudio da pronúncia, quando disponível. |
| RF07 | O sistema deve manter um histórico das últimas 10 buscas. |
| RF08 | O usuário deve poder **salvar** uma palavra com categoria, anotação e imagem escolhida (*Create*). |
| RF09 | O usuário deve poder **listar** e filtrar as palavras salvas (*Read*). |
| RF10 | O usuário deve poder **editar** uma palavra salva e marcá-la como aprendida (*Update*). |
| RF11 | O usuário deve poder **excluir** uma palavra salva, com confirmação e opção de desfazer (*Delete*). |
| RF12 | O usuário autenticado deve poder importar para a conta as palavras salvas no modo visitante. |

### 6.2 Requisitos não funcionais

| ID | Descrição |
|---|---|
| RNF01 | O aplicativo deve ser desenvolvido em Flutter, seguindo a arquitetura MVVM. |
| RNF02 | Os dados de um usuário só podem ser lidos e escritos por ele mesmo (regras do Firestore). |
| RNF03 | As respostas da Pixabay devem ficar em cache por 24 h, conforme os termos da API. |
| RNF04 | Chaves de API não devem ser versionadas no repositório. |
| RNF05 | O aplicativo deve exibir mensagens claras em caso de falha de rede ou palavra inexistente. |
| RNF06 | O aplicativo deve suportar tema claro e escuro (Material 3). |

## 7. Arquitetura e modelagem

### 7.1 Visão geral (MVVM + Repository)

```mermaid
flowchart TB
  subgraph View
    V1[SearchScreen]:::v
    V2[WordDetailScreen]:::v
    V3[SavedWordsScreen]:::v
    V4[SavedWordFormScreen]:::v
    V5[Login / Register / Profile]:::v
  end
  subgraph ViewModel
    VM1[SearchViewModel]
    VM2[SavedWordsViewModel]
    VM3[AuthViewModel]
  end
  subgraph Model
    R[[SavedWordsRepository]]
    R1[FirestoreSavedWordsRepository]
    R2[LocalSavedWordsRepository]
    S1[DictionaryApiService]
    S2[PixabayApiService]
    S3[AuthService]
  end
  V1 & V2 --> VM1
  V2 & V3 & V4 --> VM2
  V5 --> VM3
  VM1 --> S1 & S2
  VM2 --> R
  R -.implementa.- R1 & R2
  VM3 --> S3
  S1 -->|HTTP GET| API1[(Free Dictionary API)]
  S2 -->|HTTP GET| API2[(Pixabay API)]
  R1 --> FS[(Cloud Firestore)]
  R2 --> DB[(SQLite)]
  S3 --> FA[(Firebase Auth)]
  classDef v fill:#e8eaf6,stroke:#3f51b5
```

O `SavedWordsViewModel` é criado por um `ChangeNotifierProxyProvider<AuthViewModel, SavedWordsViewModel>`. Quando o modo de uso muda (visitante ↔ conta), o Provider injeta o repositório adequado, sem que o *ViewModel* ou as *views* precisem saber onde os dados estão.

### 7.2 Estrutura de pastas

```
lib/
├── main.dart                  # inicialização do Firebase e MultiProvider
├── firebase_options.dart      # gerado pelo flutterfire configure
├── core/                      # constantes, rotas, tema, validadores, estados, exceções
├── models/                    # DictionaryEntry, Meaning, PixabayImage, SavedWord
├── services/                  # acesso às APIs, ao Firebase Auth e ao SQLite
├── repositories/              # contrato do CRUD + implementações Firestore e SQLite
├── viewmodels/                # AuthViewModel, SearchViewModel, SavedWordsViewModel
└── views/
    ├── screens/               # telas
    └── widgets/               # componentes reutilizáveis
test/                          # testes de unidade
firestore.rules                # regras de segurança do Firestore
```

### 7.3 Diagrama de casos de uso

```mermaid
flowchart LR
  U((Usuário))
  V((Visitante))
  U --- UC1([Criar conta])
  U --- UC2([Entrar])
  U --- UC10([Importar palavras do visitante])
  V --- UC3([Entrar como visitante])
  U & V --- UC4([Buscar palavra])
  UC4 -.inclui.-> UC5([Ver imagens])
  UC4 -.inclui.-> UC6([Ouvir pronúncia])
  U & V --- UC7([Salvar palavra])
  U & V --- UC8([Listar / filtrar vocabulário])
  U & V --- UC9([Editar / marcar aprendida])
  U & V --- UC11([Excluir palavra])
```

### 7.4 Diagrama de classes (núcleo)

```mermaid
classDiagram
  class SavedWord {
    +String id
    +String word
    +String? phonetic
    +String definition
    +String? imageUrl
    +String note
    +String category
    +bool learned
    +DateTime createdAt
    +DateTime updatedAt
    +toJson() Map
    +toDbMap() Map
    +fromJson(Map) SavedWord
    +copyWith() SavedWord
  }
  class SavedWordsRepository {
    <<interface>>
    +getAll() Future~List~SavedWord~~
    +create(SavedWord) Future~SavedWord~
    +update(SavedWord) Future~SavedWord~
    +delete(String id) Future~void~
  }
  class FirestoreSavedWordsRepository
  class LocalSavedWordsRepository
  class SavedWordsViewModel {
    -SavedWordsRepository _repository
    +ViewState state
    +List~SavedWord~ words
    +attach(repo, owner)
    +load()
    +create(...)
    +update(SavedWord)
    +toggleLearned(SavedWord)
    +delete(String id)
    +restore(SavedWord)
    +importFrom(SavedWordsRepository)
  }
  class SearchViewModel {
    +ViewState state
    +DictionaryEntry? entry
    +List~PixabayImage~ images
    +search(String)
  }
  class DictionaryEntry {
    +String word
    +String? phonetic
    +String? audioUrl
    +List~Meaning~ meanings
  }
  SavedWordsRepository <|.. FirestoreSavedWordsRepository
  SavedWordsRepository <|.. LocalSavedWordsRepository
  SavedWordsViewModel --> SavedWordsRepository
  SavedWordsViewModel o-- SavedWord
  SearchViewModel --> DictionaryEntry
  DictionaryEntry *-- Meaning
```

### 7.5 Diagrama de sequência: busca e salvamento

```mermaid
sequenceDiagram
  actor U as Usuário
  participant S as SearchScreen
  participant SVM as SearchViewModel
  participant D as DictionaryApiService
  participant P as PixabayApiService
  participant F as SavedWordFormScreen
  participant WVM as SavedWordsViewModel
  participant R as SavedWordsRepository
  U->>S: digita "apple" e toca em Buscar
  S->>S: Form.validate()
  S->>SVM: search("apple")
  SVM-->>S: state = loading
  par em paralelo
    SVM->>D: GET /entries/en/apple
    D-->>SVM: DictionaryEntry
  and
    SVM->>P: GET /api/?q=apple (ou cache 24h)
    P-->>SVM: List<PixabayImage>
  end
  SVM-->>S: state = success (notifyListeners)
  U->>F: abre detalhes → Salvar (rota com argumentos)
  F->>F: Form.validate()
  F->>WVM: create(word, definição, categoria, nota, imagem)
  WVM->>R: create(SavedWord)
  R-->>WVM: SavedWord
  WVM-->>F: notifyListeners
  F-->>U: Navigator.pop(result) + SnackBar
```

### 7.6 Mapeamento dos conteúdos da disciplina

| Conteúdo | Onde foi aplicado |
|---|---|
| *Widgets* (Scaffold, Row, Column, Text, Image, Icon, Buttons) | Todas as telas |
| `StatefulWidget` e *callbacks* para o pai | Formulários; `ImagePickerGrid` notifica a imagem escolhida via `onSelected` |
| `InheritedWidget` / Provider | `MultiProvider` em `main.dart`; `ChangeNotifierProxyProvider` |
| Navegação com rotas e parâmetros | `core/routes.dart`: `WordDetailArgs` e `WordFormArgs`. O formulário devolve o `SavedWord` com `Navigator.pop(context, result)` |
| Abas inferiores | `HomeShell`: `NavigationBar` com Buscar / Vocabulário / Perfil |
| Abas superiores | `WordDetailScreen`: `TabBar` com Significados / Imagens / Sinônimos |
| Navegação lateral | `AppDrawer` (`NavigationDrawer`) |
| `ListView` estático, *builder* e *separated* | `AboutScreen` (estático), `SavedWordsScreen` (*builder*), histórico e significados (*separated*) |
| Lista dinâmica (inserir, remover, atualizar) | Vocabulário com `Dismissible`, desfazer exclusão e marcação de aprendida |
| `Form` e validação | Login, cadastro, busca e formulário de palavra (`core/validators.dart`) |
| Consumo de API REST com `http` | `DictionaryApiService`, `PixabayApiService` |
| CRUD | `SavedWordsRepository` (Firestore e SQLite) |
| MVVM | Pastas `models/`, `viewmodels/` e `views/` |
| Persistência | SQLite (palavras do visitante), `shared_preferences` (histórico, modo, cache) e Firestore |

## 8. Resultados

O aplicativo atendeu a todos os requisitos funcionais listados. As capturas abaixo foram feitas em um Motorola moto g75 5G (Android), com o usuário autenticado no Firebase. Os dados pessoais foram borrados.

### 8.1 Busca e consulta (Free Dictionary API + Pixabay API)

| Busca | Significados | Imagens | Sinônimos |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/busca.png" width="200"> | <img src="docs/screenshots/detalhes.png" width="200"> | <img src="docs/screenshots/imagens.png" width="200"> | <img src="docs/screenshots/sinonimos.png" width="200"> |
| Formulário de busca validado; resultado com a primeira imagem da Pixabay (RF04, RF05) | Aba superior com definições e exemplos agrupados por classe gramatical | Grade de imagens selecionáveis, com crédito à Pixabay | Sinônimos e antônimos extraídos da API |

### 8.2 CRUD do vocabulário

| Create / Update | Validação | Read (lista) | Delete |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/formulario.png" width="200"> | <img src="docs/screenshots/validacao.png" width="200"> | <img src="docs/screenshots/vocabulario.png" width="200"> | <img src="docs/screenshots/excluir.png" width="200"> |
| Formulário com definição, categoria, anotação, status e imagem (RF08, RF10) | Mensagem de erro ao deixar a definição vazia | Lista dinâmica com filtros e marcação de aprendida (RF09) | Exclusão por gesto de arrastar com confirmação (RF11) |

### 8.3 Navegação e conta

| Menu lateral | Perfil |
|:---:|:---:|
| <img src="docs/screenshots/menu.png" width="200"> | <img src="docs/screenshots/perfil.png" width="200"> |
| Navegação lateral (`NavigationDrawer`) | Estatísticas, modo de armazenamento e importação dos dados do visitante (RF12) |

Principais funcionalidades obtidas:

- Busca com validação, indicador de carregamento e tratamento de palavra inexistente (HTTP 404) e de falta de internet.
- Requisições ao dicionário e à Pixabay feitas em paralelo, com cache local de 24 h para as imagens.
- CRUD completo, com exclusão por gesto de arrastar, confirmação e "Desfazer".
- Alternância transparente entre armazenamento local e na nuvem, conforme o modo de uso.
- Isolamento dos dados por usuário, garantido pelas regras de segurança do Firestore.

## 9. Testes

Foram implementados **20 testes de unidade** (`flutter test`):

| Arquivo | O que verifica |
|---|---|
| `test/validators_test.dart` | Regras de e-mail, senha, confirmação, palavra de busca, categoria e tamanho da anotação |
| `test/models_test.dart` | Conversão do JSON real da Free Dictionary API, serialização de `SavedWord` (Firestore e SQLite) e `copyWith` |
| `test/saved_words_viewmodel_test.dart` | CRUD completo, filtros, desfazer exclusão, importação sem duplicatas e tratamento de erro, usando um repositório *fake* em memória |

O uso de um repositório *fake* só é possível porque o *ViewModel* depende da abstração `SavedWordsRepository`. Isso evidencia um dos benefícios da arquitetura adotada.

```bash
flutter analyze   # análise estática: nenhum problema encontrado
flutter test      # 20 testes aprovados
```

## 10. Como executar

### 10.1 Pré-requisitos

- Flutter estável com Dart 3.13 ou superior, Android SDK e um emulador ou aparelho Android
- JDK 17 ou 21 (o Gradle do Android não compila com um JRE sem `javac`)
- Conta gratuita na [Pixabay](https://pixabay.com/api/docs/) para obter a chave da API
- Projeto no [Firebase Console](https://console.firebase.google.com/) (opcional: sem ele, o app funciona apenas no modo visitante)

### 10.2 Passo a passo

```bash
git clone https://github.com/<usuario>/dicionario_visual.git
cd dicionario_visual
flutter pub get
```

**Chave da Pixabay:** copie o arquivo de exemplo e preencha a chave. O `.env` está no `.gitignore` e é obrigatório para compilar (ele é empacotado como *asset* e lido pelo `flutter_dotenv`).

```bash
cp .env.example .env
```

**Firebase** (para habilitar contas):

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Depois, no console do Firebase:

1. Em *Authentication → Sign-in method*, ative **E-mail/senha**.
2. Crie o **Cloud Firestore** e publique as regras do arquivo [`firestore.rules`](firestore.rules).

**Executar:**

```bash
flutter run
```

## 11. Limitações e trabalhos futuros

- **Idioma:** a Free Dictionary API oferece apenas inglês. Uma evolução seria integrar a Wiktionary REST API para outros idiomas.
- **Plataformas:** o `sqflite` não funciona na Web. Uma alternativa seria usar `sqflite_common_ffi_web` ou Hive.
- **Imagens:** palavras abstratas (por exemplo, *although*) podem retornar imagens pouco representativas. Uma melhoria seria permitir que o usuário refine o termo de busca da imagem.
- **Revisão espaçada:** implementar um modo de estudo com *flashcards* e repetição espaçada.
- **Sincronização:** sincronizar automaticamente os dados do visitante ao criar a conta, sem depender da importação manual.

## 12. Conclusão

O objetivo geral foi alcançado: o Dicionário Visual consome duas APIs REST, realiza CRUD com persistência local e em nuvem e integra os conteúdos da disciplina em uma aplicação coesa. A arquitetura MVVM com o padrão *Repository* mostrou-se adequada. Ela permitiu trocar a fonte de dados conforme o modo de uso e testar a lógica de negócio de forma isolada. A análise prévia das APIs também foi relevante, pois revelou que nenhuma delas permitia escrita e levou à adoção do Firebase e do SQLite.

---

## Referências

FIELDING, R. T. **Architectural styles and the design of network-based software architectures**. 2000. Tese (Doutorado em Ciência da Computação) – University of California, Irvine, 2000.

FIREBASE. **Firebase documentation**. Google, 2026. Disponível em: https://firebase.google.com/docs. Acesso em: 9 dez. 2026.

FLUTTER. **Flutter documentation**. Google, 2026. Disponível em: https://docs.flutter.dev. Acesso em: 9 dez. 2026.

FLUTTER. **Guide to app architecture**. Google, 2026. Disponível em: https://docs.flutter.dev/app-architecture. Acesso em: 9 dez. 2026.

FOWLER, M. **Patterns of enterprise application architecture**. Boston: Addison-Wesley, 2002.

FREE DICTIONARY API. **Free Dictionary API**. 2026. Disponível em: https://dictionaryapi.dev. Acesso em: 9 dez. 2026.

GIL, A. C. **Como elaborar projetos de pesquisa**. 6. ed. São Paulo: Atlas, 2017.

MICROSOFT. **Model-View-ViewModel (MVVM)**. 2024. Disponível em: https://learn.microsoft.com/dotnet/architecture/maui/mvvm. Acesso em: 9 dez. 2026.

PAIVIO, A. **Mental representations: a dual coding approach**. New York: Oxford University Press, 1986.

PIXABAY. **Pixabay API documentation**. 2026. Disponível em: https://pixabay.com/api/docs/. Acesso em: 9 dez. 2026.

PROVIDER. **provider | Flutter package**. 2026. Disponível em: https://pub.dev/packages/provider. Acesso em: 9 dez. 2026.
