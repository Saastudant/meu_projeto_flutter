import 'package:aula1/banco/usuarioDAO.dart';
import 'package:aula1/restaurante.dart';
import 'package:flutter/material.dart';

import 'banco/resturanteDAO.dart';

class telaHome extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => telaHomeState();
}

class telaHomeState extends State<telaHome> {
  // Acesso ao nome do usuário logado
  final nome = UsuarioDAO.usuarioLogado.nome;

  List<Restaurante> restaurantes = [];
  bool isLoading = true; // Novo: Estado para controle de carregamento

  // Novo: Estado e função para controle da BottomNavigationBar
  int _selectedIndex = 0;
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Adicionar lógica de navegação/troca de tela aqui
  }

  Future<void> carregarRestaurantes() async {
    try {
      final lista = await RestauranteDAO.listarTodos();
      setState(() {
        restaurantes = lista;
        isLoading = false; // Define como falso após o carregamento bem-sucedido
      });
    } catch (e) {
      // Novo: Adicionar tratamento de erro (ex: exibir um Toast ou Dialog)
      print('Erro ao carregar restaurantes: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    carregarRestaurantes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Novo: Usando Flexible para garantir que o título não estoure
        title: Flexible(
          child: Text(
            'Olá, $nome!',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: const [
          // Novo: Ícone mais relevante para uma Home (ex: Perfil ou Busca)
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Slider de Culinárias (Bandeiras + Nomes)
            const Text(
              'Explore Culinárias',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), // Usando .bold
            ),
            const SizedBox(height: 10),
            SizedBox(
                width: double.infinity,
                height: 150, // Mantive a altura, mas o conteúdo é mais informativo
                child: ImagensSlider() // Adicione 'const'
            ),

            const SizedBox(height: 20),


          ],
        ),
      ),
      // 3. BottomNavigationBar (Melhorada a consistência e funcionalidade)
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex, // Usa o estado
        onTap: _onItemTapped, // Usa a função de toque
        items: const <BottomNavigationBarItem>[
          // Home
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),
          // Descontos/Ofertas
          BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: 'Ofertas'),
          // Pedidos
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Meus Pedidos'),
        ],
      ),
    );
  }
}

// =========================================================
// CLASSE ALTERADA: ImagensSlider (Carrossel de Bandeiras + Nomes)
// =========================================================

class ImagensSlider extends StatelessWidget {
  // Mock de dados para simular as culinárias e bandeiras
  final List<Map<String, String>> culinariasMock = const [
    {'nome': 'Italiana', 'bandeira_url': 'assets/italia.png'},
    {'nome': 'Japonesa', 'bandeira_url': 'assets/japao.png'},
    {'nome': 'Mexicana', 'bandeira_url': 'assets/mexico.png'},
    {'nome': 'Brasileira', 'bandeira_url': 'assets/brasil.png'},
    {'nome': 'Tailandesa', 'bandeira_url': 'assets/tailandia.png'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: culinariasMock.length,
      itemBuilder: (context, index) {
        final culinaria = culinariasMock[index];

        // Container principal que define a área de cada item no carrossel
        return Container(
          width: 120, // Largura fixa do item
          margin: const EdgeInsets.only(right: 16.0), // Espaçamento entre os itens

          child: Column(
            // Alinha a coluna no topo e centraliza o conteúdo horizontalmente
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Imagem da Bandeira
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.0), // Borda arredondada
                  child: Container(
                    decoration: BoxDecoration(
                      // Adiciona uma borda sutil para destaque
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                    ),
                    child: Image.asset(
                      culinaria['bandeira_url']!,
                      fit: BoxFit.cover,
                      // Tratamento de erro (caso a imagem não seja encontrada)
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          alignment: Alignment.center,
                          child: const Icon(Icons.flag_outlined, size: 40, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8.0), // Espaço entre imagem e texto

              // 2. Nome da Culinária
              Text(
                culinaria['nome']!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}