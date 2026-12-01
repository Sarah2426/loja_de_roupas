
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/produto.dart';
import '../models/roupa.dart';
import '../models/calcado.dart';
import '../models/acessorio.dart';

class ArmazenamentoProdutos {
  static const String chave = 'produtos_cadastrados';

  // Verifica se já existem dados armazenados.
  static Future<bool> existeDadosSalvos() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(chave);
  }

  // Salva a lista de produtos.
  static Future<void> salvar(List<Produto> produtos) async {
    final prefs = await SharedPreferences.getInstance();

    final lista = produtos.map((produto) {
      final Map<String, dynamic> dados = {
        'id': produto.id,
        'nome': produto.nome,
        'preco': produto.preco,
        'estoque': produto.estoque,
        'descricao': produto.descricao,
      };

      if (produto is Roupa) {
        dados['tipoProduto'] = 'roupa';
        dados['tamanho'] = produto.tamanho;
        dados['cor'] = produto.cor;
        dados['tecido'] = produto.tecido;
      } else if (produto is Calcado) {
        dados['tipoProduto'] = 'calcado';
        dados['tamanho'] = produto.tamanho;
        dados['tipo'] = produto.tipo;
        dados['impermeavel'] = produto.impermeavel;
      } else if (produto is Acessorio) {
        dados['tipoProduto'] = 'acessorio';
        dados['tipo'] = produto.tipo;
        dados['material'] = produto.material;
        dados['personalizavel'] = produto.personalizavel;
      } else {
        dados['tipoProduto'] = 'produto';
      }

      return dados;
    }).toList();

    await prefs.setString(chave, jsonEncode(lista));
  }

  // Recupera os produtos armazenados.
  static Future<List<Produto>> carregar() async {
    final prefs = await SharedPreferences.getInstance();

    final String? dados = prefs.getString(chave);

    if (dados == null) {
      return [];
    }

    final List<dynamic> lista = jsonDecode(dados);

    return lista.map<Produto>((item) {
      final produto = Map<String, dynamic>.from(item);

      switch (produto['tipoProduto']) {
        case 'roupa':
          return Roupa(
            id: produto['id'],
            nome: produto['nome'],
            preco: (produto['preco'] as num).toDouble(),
            estoque: produto['estoque'],
            descricao: produto['descricao'],
            tamanho: produto['tamanho'],
            cor: produto['cor'],
            tecido: produto['tecido'],
          );

        case 'calcado':
          return Calcado(
            id: produto['id'],
            nome: produto['nome'],
            preco: (produto['preco'] as num).toDouble(),
            estoque: produto['estoque'],
            descricao: produto['descricao'],
            tamanho: produto['tamanho'],
            tipo: produto['tipo'],
            impermeavel: produto['impermeavel'],
          );

        case 'acessorio':
          return Acessorio(
            id: produto['id'],
            nome: produto['nome'],
            preco: (produto['preco'] as num).toDouble(),
            estoque: produto['estoque'],
            descricao: produto['descricao'],
            tipo: produto['tipo'],
            material: produto['material'],
            personalizavel: produto['personalizavel'],
          );

        default:
          return Produto(
            id: produto['id'],
            nome: produto['nome'],
            preco: (produto['preco'] as num).toDouble(),
            estoque: produto['estoque'],
            descricao: produto['descricao'],
          );
      }
    }).toList();
  }
}
