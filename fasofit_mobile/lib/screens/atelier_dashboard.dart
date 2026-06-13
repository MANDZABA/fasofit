import 'package:fasofit_mobile/services/api_service.dart';
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF009E49); // Vert Faso
  static const Color secondary = Color(0xFFFFD700); // Or / Jaune
  static const Color background = Color(0xFFF8F9FA);
  static const Color textDark = Color(0xFF212529);
  static const Color textLight = Color(0xFF6C757D);
  static const Color white = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
}

class AtelierDashboard extends StatefulWidget {
  final String token; // Passe le token récupéré à la connexion
  const AtelierDashboard({super.key, required this.token});

  @override
  State<AtelierDashboard> createState() => _AtelierDashboardState();
}

class _AtelierDashboardState extends State<AtelierDashboard> {
  int _currentIndex = 0;

  late List<Widget> _pages;
  @override
  void initState() {
    super.initState();

    // 3. On distribue le token aux onglets qui en ont besoin pour leurs appels API
    _pages = [
      DashboardTab(userToken: widget.token), // Onglet Aperçu / Stats
      ProductionTab(
        userToken: widget.token,
      ), // Onglet Production (déjà configuré)
      const CatalogTab(), // Onglet Catalogue
      const WalletTab(), // Onglet Portefeuille (à lier plus tard)
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Espace Créateur",
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: AppColors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        backgroundColor: AppColors.white,
        elevation: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Aperçu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.content_cut_outlined),
            activeIcon: Icon(Icons.content_cut),
            label: 'Production',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.style_outlined),
            activeIcon: Icon(Icons.style),
            label: 'Catalogue',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'Portefeuille',
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// 1. TABLEAU DE BORD (Commandes actives, Revenus du mois, Avis clients)
// =========================================================================
class DashboardTab extends StatelessWidget {
  final String userToken;
  const DashboardTab({super.key, required this.userToken});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ravi de vous revoir !",
            style: TextStyle(fontSize: 14, color: AppColors.textLight),
          ),
          const Text(
            "Mon Ateliert",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 20),

          // Cartes de statistiques clés
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  title: "Revenus du mois",
                  value: "350 000 F",
                  icon: Icons.payments_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKpiCard(
                  title: "Commandes actives",
                  value: "8 en cours",
                  icon: Icons.shopping_bag_outlined,
                  color: AppColors.secondary,
                  iconColor: AppColors.textDark,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Text(
            "Derniers avis clients",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),

          // Liste des avis clients
          _buildReviewCard(
            clientName: "Mariam Diallo",
            rating: 5,
            comment:
                "La robe en Faso Dan Fani est magnifique ! Les mesures sont parfaites, aucun ajustement nécessaire. Je recommande vivement.",
          ),
          _buildReviewCard(
            clientName: "Oumar Compaoré",
            rating: 4,
            comment:
                "Très bon travail sur l'ensemble trois pièces en Koko Dunda. Juste un petit jour de retard sur la livraison, mais la qualité y est.",
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(icon, color: iconColor ?? color),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard({
    required String clientName,
    required int rating,
    required String comment,
  }) {
    return Card(
      color: AppColors.white,
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  clientName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      Icons.star,
                      color: index < rating
                          ? AppColors.secondary
                          : Colors.grey.shade300,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              comment,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textLight,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 2. PRODUCTION (Mise à jour statuts + Fiches techniques & Mesures intégrées)
// =========================================================================
class ProductionTab extends StatefulWidget {
  final String userToken; // Passe le token récupéré à la connexion

  const ProductionTab({super.key, required this.userToken});

  @override
  State<ProductionTab> createState() => _ProductionTabState();
}

class _ProductionTabState extends State<ProductionTab> {
  late Future<List<dynamic>?> _ordersFuture;

  @override
  void initState() {
    super.initState();
    // Chargement initial des données depuis Django
    _ordersFuture = ApiService.getProductionOrders(widget.userToken);
  }

  // Fonction pour faire passer la commande à l'étape suivante via l'API
  void _handleStatusUpdate(String orderId, String currentStatus) async {
    List<String> steps = ["En Coupe", "En Couture", "Finitions", "Prêt"];
    int currentIndex = steps.indexOf(currentStatus);

    if (currentIndex < steps.length - 1) {
      String nextStatus = steps[currentIndex + 1];

      // L'attente asynchrone (Async Gap) se produit ici
      bool success = await ApiService.updateOrderStatus(
        widget.userToken,
        orderId,
        nextStatus,
      );

      // CORRECTION : Sécurité anti-crash si l'utilisateur a quitté l'écran entre-temps
      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Commande $orderId passée à : $nextStatus")),
        );
        // On rafraîchit l'affichage
        setState(() {
          _ordersFuture = ApiService.getProductionOrders(widget.userToken);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Échec de la mise à jour du statut")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>?>(
      future: _ordersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return const Center(
            child: Text(
              "Erreur de chargement des commandes ou serveur Django hors ligne.",
            ),
          );
        }

        final orders = snapshot.data!;
        if (orders.isEmpty) {
          return const Center(
            child: Text("Aucune commande en cours dans l'atelier."),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return Card(
              color: AppColors.white,
              margin: const EdgeInsets.only(bottom: 14),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order["reference"] ?? "#CMD",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textLight,
                          ),
                        ),
                        Chip(
                          label: Text(
                            order["status"] ?? "Statut",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: order["status"] == "Prêt"
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : AppColors.secondary.withValues(alpha: 0.2),
                        ),
                      ],
                    ),
                    Text(
                      order["model_name"] ?? "Modèle inconnu",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Client : ${order["client_name"]}",
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // Ici tu passes l'objet 'order' complet avec ses mesures à ton bottom sheet
                              _openTechnicalSheet(order);
                            },
                            icon: const Icon(Icons.art_track, size: 18),
                            label: const Text("Fiche Technique"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (order["status"] != "Prêt")
                          IconButton.filled(
                            onPressed: () => _handleStatusUpdate(
                              order["id"].toString(),
                              order["status"],
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                            icon: const Icon(
                              Icons.forward,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Affiche la Fiche Technique sous forme de Bottom Sheet
  void _openTechnicalSheet(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        Map<String, String> measures = Map<String, String>.from(
          order["measures"],
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "FICHE TECHNIQUE",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    order["id"],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Text(
                order["model"],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Client : ${order["client"]}",
                style: const TextStyle(color: AppColors.textLight),
              ),
              const SizedBox(height: 20),

              // Zone Mesures Automatiques
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.straighten, color: AppColors.primary, size: 18),
                    SizedBox(width: 8),
                    Text(
                      "Mesures client intégrées automatiquement",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Grille d'affichage des mesures de la fiche
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: measures.entries.map((entry) {
                  return Container(
                    width: (MediaQuery.of(context).size.width - 50) / 2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                        Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

// =========================================================================
// 3. CATALOGUE (Ajout/Modification de modèles avec Photos)
// =========================================================================
class CatalogTab extends StatelessWidget {
  const CatalogTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: 3,
        itemBuilder: (context, index) {
          List<Map<String, String>> catalogItems = [
            {
              "title": "Boubou Riche brodé",
              "price": "45 000 F",
              "cat": "Traditionnel",
            },
            {
              "title": "Veste Casual KokoDunda",
              "price": "25 000 F",
              "cat": "Moderne",
            },
            {
              "title": "Robe d'été Dan Fani",
              "price": "30 000 F",
              "cat": "Femme",
            },
          ];
          final item = catalogItems[index];
          return Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.photo_library_outlined,
                        size: 40,
                        color: AppColors.textLight,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item["cat"]!,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        item["title"]!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item["price"]!,
                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {}, // Modification
                            child: const Icon(
                              Icons.edit_note,
                              color: AppColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {}, // Ajout de modèle
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_a_photo_outlined, color: Colors.white),
        label: const Text("Modèle", style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

// =========================================================================
// 4. PORTEFEUILLE & REVERSEMENTS (Historique & Soldes de reversements)
// =========================================================================
class WalletTab extends StatelessWidget {
  const WalletTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Liste fictive de l'historique des reversements
    final List<Map<String, String>> history = [
      {
        "date": "02 Juin 2026",
        "amount": "150 000 F",
        "method": "Orange Money",
        "status": "Succès",
      },
      {
        "date": "24 Mai 2026",
        "amount": "85 000 F",
        "method": "Moov Money",
        "status": "Succès",
      },
      {
        "date": "10 Mai 2026",
        "amount": "115 000 F",
        "method": "Wave",
        "status": "Succès",
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Carte Solde Principal
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, Color(0xFF007A38)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Solde disponible",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 6),
                const Text(
                  "125 450 FCFA",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: AppColors.textDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "Demander un reversement",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            "Historique des reversements",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) {
                final payout = history[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: AppColors.background,
                            child: Icon(
                              Icons.arrow_downward,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payout["method"]!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                payout["date"]!,
                                style: const TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "- ${payout["amount"]!}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          Text(
                            payout["status"]!,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
