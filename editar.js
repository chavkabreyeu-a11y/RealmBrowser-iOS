const fs = require("fs");
const Realm = require("realm");

async function main() {
  const arquivos = fs.readdirSync(".").filter(file => file.endsWith(".realm"));
  if (arquivos.length === 0) throw new Error("Nenhum arquivo .realm encontrado.");

  const arquivoAlvo = arquivos[0];
  const realm = await Realm.open({ path: arquivoAlvo });

  // Lista as tabelas e registros no log do GitHub Actions para você ver
  realm.schema.forEach(tabela => {
    console.log(`\n=== Tabela: ${tabela.name} ===`);
    console.log(JSON.stringify(realm.objects(tabela.name), null, 2));
  });

  realm.write(() => {
    // COLOQUE SUA EDIÇÃO AQUI DEPOIS DE VER OS NOMES DAS TABELAS NO LOG
    // Exemplo:
    // const itens = realm.objects("NomeDaTabela");
    // if (itens.length > 0) itens[0].campo = "novo_valor";
  });

  realm.close();
}

main();
