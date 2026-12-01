
import 'package:flutter/material.dart';

import '../models/acessorio.dart';
import '../models/calcado.dart';
import '../models/produto.dart';
import '../models/roupa.dart';
import 'detalhes_produto.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Loja',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ListaProdutosPage(),
    );
  }
}

class ListaProdutosPage extends StatefulWidget {
  const ListaProdutosPage({super.key});

  @override
  State<ListaProdutosPage> createState() => _ListaProdutosPageState();
}

class _ListaProdutosPageState extends State<ListaProdutosPage> {
  final nomeController = TextEditingController();
  final precoController = TextEditingController();
  final estoqueController = TextEditingController();

  final List<Produto> produtos = [
    Roupa(
      id: 1,
      nome: 'Camiseta',
      preco: 49.90,
      estoque: 10,
      tamanho: 'M',
      cor: 'Preto',
      tecido: 'Algodão',
    ),
    Calcado(
      id: 2,
      nome: 'Tênis',
      preco: 150.00,
      estoque: 8,
      tamanho: 38,
      tipo: 'Esportivo',
      impermeavel: true,
    ),
    Acessorio(
      id: 3,
      nome: 'Colar',
      preco: 35.00,
      estoque: 12,
      tipo: 'Bijuteria',
      material: 'Aço',
      personalizavel: true,
    ),
    Roupa(
      id: 4,
      nome: 'Calça Jeans',
      preco: 149.90,
      estoque: 15,
      descricao: 'Corte reto',
      tamanho: '42',
      cor: 'Azul',
      tecido: 'Jeans',
    ),
    Calcado(
      id: 5,
      nome: 'Bota de Chuva',
      preco: 119.90,
      estoque: 12,
      tamanho: 38,
      tipo: 'Bota',
      impermeavel: true,
    ),
    Acessorio(
      id: 6,
      nome: 'Cinto de Couro',
      preco: 79.90,
      estoque: 20,
      tipo: 'Cinto',
      material: 'Couro',
    ),
  ];

  void cadastrarProduto() {
    final nome = nomeController.text.trim();

    final preco = double.tryParse(
      precoController.text.trim().replaceAll(',', '.'),
    );

    final estoque = int.tryParse(estoqueController.text.trim());

    if (nome.isEmpty || preco == null || estoque == null) {
      mostrarMensagem('Preencha todos os campos corretamente.');
      return;
    }

    if (preco < 0 || estoque < 0) {
      mostrarMensagem('Preço e estoque não podem ser negativos.');
      return;
    }

    final novoId = produtos.isEmpty
        ? 1
        : produtos.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1;

    setState(() {
      produtos.add(
        Produto(
          id: novoId,
          nome: nome,
          preco: preco,
          estoque: estoque,
        ),
      );
    });

    nomeController.clear();
    precoController.clear();
    estoqueController.clear();

    mostrarMensagem('Produto cadastrado com sucesso!');
  }

  void removerProduto(int index) {
    setState(() {
      produtos.removeAt(index);
    });

    mostrarMensagem('Produto removido com sucesso!');
  }

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  void dispose() {
    nomeController.dispose();
    precoController.dispose();
    estoqueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema de Loja'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cadastrar produto',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextField(
                    controller: nomeController,
                    decoration: const InputDecoration(
                      labelText: 'Nome do produto',
                    ),
                  ),
                  TextField(
                    controller: precoController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Preço',
                      prefixText: 'R\$ ',
                    ),
                  ),
                  TextField(
                    controller: estoqueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantidade em estoque',
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: cadastrarProduto,
                      icon: const Icon(Icons.add),
                      label: const Text('Cadastrar produto'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            child: ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('Resumo de produtos'),
              trailing: Text(
                '${produtos.length} cadastrados',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: produtos.length,
              itemBuilder: (context, index) {
                final produto = produtos[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    // Abre a tela de detalhes ao selecionar o produto.
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetalhesProdutoPage(
                            produto: produto,
                          ),
                        ),
                      );
                    },

                    leading: Icon(_icone(produto), size: 35),
                    title: Text(produto.nome),
                    subtitle: Text(
                      '${_detalhes(produto)}\n'
                      'Estoque: ${produto.estoque} unidades',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'R\$ ${produto.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remover produto',
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () => removerProduto(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _icone(Produto produto) {
    if (produto is Roupa) return Icons.checkroom;
    if (produto is Calcado) return Icons.directions_walk;
    if (produto is Acessorio) return Icons.watch;
    return Icons.shopping_bag;
  }

  String _detalhes(Produto produto) {
    if (produto is Roupa) {
      return 'Tamanho ${produto.tamanho} • ${produto.cor} • ${produto.tecido}';
    }

    if (produto is Calcado) {
      final chuva = produto.adequadoParaChuva()
          ? 'serve para chuva'
          : 'não serve para chuva';

      return 'Nº ${produto.tamanho} • ${produto.tipo} • $chuva';
    }

    if (produto is Acessorio) {
      final pers = produto.podePersonalizar()
          ? 'personalizável'
          : 'não personalizável';

      return '${produto.tipo} • ${produto.material} • $pers';
    }

    return produto.descricao ?? '';
  }
}
