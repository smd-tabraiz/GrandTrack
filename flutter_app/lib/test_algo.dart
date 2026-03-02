import 'package:algorand_dart/algorand_dart.dart';

void main() async {
  final algodClient = AlgodClient(
    apiUrl: 'https://testnet-api.algonode.cloud',
  );
  final algorand = Algorand(algodClient: algodClient);
  
  final status = await algorand.status();
  print('Network status: ${status.lastRound}');
}
