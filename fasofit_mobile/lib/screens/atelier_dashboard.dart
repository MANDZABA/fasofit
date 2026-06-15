import 'package:fasofit_mobile/services/api_service.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../main.dart';
import 'dart:async';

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
      ProductionTab(userToken: widget.token), // Onglet Production
      CatalogTab(userToken: widget.token), // Onglet Catalogue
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
  // ← Ajoute cette classe
  final String userToken;
  const ProductionTab({super.key, required this.userToken});

  @override
  State<ProductionTab> createState() => _ProductionTabState();
}

class _ProductionTabState extends State<ProductionTab> {
  late Future<List<dynamic>?> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = ApiService.getProductionOrders(widget.userToken);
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
            child: Text("Erreur de chargement des commandes."),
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
              child: InkWell(
                onTap: () => _openOrderDetail(order),
                borderRadius: BorderRadius.circular(12),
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
                          _buildStatusChip(
                            order["statut_production"] ?? "Statut",
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        order["modele_titre"] ?? "Modèle inconnu",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Client : ${order["client_name"] ?? "Inconnu"}",
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Toucher pour plus de details",
                        style: TextStyle(
                          color: AppColors.primary.withValues(alpha: 0.7),
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'commande':
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade700;
        break;
      case 'confirme':
        bgColor = Colors.blue.shade50;
        textColor = Colors.blue.shade700;
        break;
      case 'en_production':
        bgColor = AppColors.secondary.withValues(alpha: 0.2);
        textColor = AppColors.textDark;
        break;
      case 'pret':
        bgColor = AppColors.primary.withValues(alpha: 0.1);
        textColor = AppColors.primary;
        break;
      case 'livre':
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        break;
      default:
        bgColor = Colors.grey.shade100;
        textColor = AppColors.textLight;
    }

    return Chip(
      label: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      backgroundColor: bgColor,
      side: BorderSide.none,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  // ========================================================
  // openOrderDetail
  // ========================================================
  void _openOrderDetail(Map<String, dynamic> order) {
    final String orderId = order["id"]?.toString() ?? "";
    final String currentStatus = order["statut_production"] ?? "commande";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.85,
              maxChildSize: 0.95,
              minChildSize: 0.4,
              expand: false,
              builder: (context, scrollController) {
                return SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Indicateur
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

                        // En-tête commande
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "COMMANDE ${order["reference"] ?? "#CMD"}",
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                letterSpacing: 1.2,
                              ),
                            ),
                            _buildStatusChip(currentStatus),
                          ],
                        ),
                        const Divider(height: 24),

                        // Modèle
                        Text(
                          order["modele_titre"] ?? "Modele inconnu",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // Client (utilise client_name)
                        Text(
                          "Client : ${order["client_name"] ?? "Inconnu"}",
                          style: const TextStyle(color: AppColors.textLight),
                        ),
                        const SizedBox(height: 16),

                        // Fiche technique
                        _buildTechnicalSheet(order),
                        const SizedBox(height: 20),

                        // Changer statut
                        const Text(
                          "Changer le statut",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildStatusButtons(
                          orderId,
                          currentStatus,
                          setModalState,
                        ),
                        const SizedBox(height: 16),

                        // Fermer
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textLight,
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text("Fermer"),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildTechnicalSheet(Map<String, dynamic> order) {
    final measures = Map<String, String>.from(
      order["fiche_technique"]?["mesures_integrees"] ?? {},
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.straighten, color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Text(
                "Fiche Technique",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (measures.isEmpty)
            const Text(
              "Aucune mesure enregistree",
              style: TextStyle(color: AppColors.textLight, fontSize: 13),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: measures.entries.map((entry) {
                return Container(
                  width: (MediaQuery.of(context).size.width - 80) / 2,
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
  }

  Widget _buildStatusButtons(
    String orderId,
    String currentStatus,
    StateSetter setModalState,
  ) {
    final List<Map<String, String>> statuses = [
      {'label': 'Confirmer', 'value': 'confirme', 'icon': 'check'},
      {
        'label': 'En Production',
        'value': 'en_production',
        'icon': 'engineering',
      },
      {'label': 'Prêt', 'value': 'pret', 'icon': 'inventory'},
      {'label': 'Livrer', 'value': 'livre', 'icon': 'shipping'},
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: statuses.map((s) {
        final isCurrent = currentStatus == s['value'];

        return ElevatedButton.icon(
          onPressed: isCurrent
              ? null
              : () async {
                  Navigator.pop(context);
                  final success = await ApiService.updateOrderStatus(
                    widget.userToken,
                    orderId,
                    s['value']!,
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? "Statut mis a jour : ${s['label']}"
                              : "Echec de la mise a jour",
                        ),
                        backgroundColor: success
                            ? AppColors.primary
                            : Colors.red,
                      ),
                    );
                    if (success) {
                      setState(() {
                        _ordersFuture = ApiService.getProductionOrders(
                          widget.userToken,
                        );
                      });
                    }
                  }
                },
          icon: Icon(
            s['icon'] == 'check'
                ? Icons.check_circle_outline
                : s['icon'] == 'engineering'
                ? Icons.engineering_outlined
                : s['icon'] == 'inventory'
                ? Icons.inventory_2_outlined
                : Icons.local_shipping_outlined,
            size: 18,
          ),
          label: Text(s['label']!, style: const TextStyle(fontSize: 12)),
          style: ElevatedButton.styleFrom(
            backgroundColor: isCurrent ? AppColors.primary : AppColors.white,
            foregroundColor: isCurrent ? Colors.white : AppColors.primary,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.3),
            disabledForegroundColor: Colors.white,
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            elevation: 0,
          ),
        );
      }).toList(),
    );
  }
}

// =========================================================================
// 3. CATALOGUE DYNAMIQUE
// =========================================================================
class CatalogTab extends StatefulWidget {
  final String? userToken;
  const CatalogTab({super.key, this.userToken});

  @override
  State<CatalogTab> createState() => _CatalogTabState();
}

class _CatalogTabState extends State<CatalogTab> {
  late Future<List<dynamic>?> _catalogueFuture;
  String _selectedCategory = 'Tous';
  String _selectedGenre = 'Tous';
  String? _searchQuery;
  String? _prixMax;
  bool _tendanceOnly = false;

  final List<String> _categories = [
    'Tous',
    'traditionnel',
    'moderne',
    'pagne',
    'bazin',
  ];
  final List<String> _genres = ['Tous', 'femme', 'homme', 'enfant', 'mixte'];

  @override
  void initState() {
    super.initState();
    _loadCatalogue();
  }

  void _loadCatalogue() {
    setState(() {
      _catalogueFuture = ApiService.getCatalogueDecouverte(
        categorie: _selectedCategory == 'Tous' ? null : _selectedCategory,
        genre: _selectedGenre == 'Tous' ? null : _selectedGenre,
        search: _searchQuery,
        prixMax: _prixMax,
        tendance: _tendanceOnly ? 'true' : null,
      );
    });
  }

  String _formatPrice(dynamic price) {
    if (price == null) return "0";
    final number = double.tryParse(price.toString()) ?? 0;
    return number
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]} ',
        );
  }

  // ========================================================
  // FILTRE BOTTOM SHEET
  // ========================================================
  void _showFilterSheet() {
    String tempCategory = _selectedCategory;
    String tempGenre = _selectedGenre;
    String? tempSearch = _searchQuery;
    String? tempPrixMax = _prixMax;
    bool tempTendance = _tendanceOnly;

    final searchController = TextEditingController(text: _searchQuery);
    final prixController = TextEditingController(text: _prixMax);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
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
                  const SizedBox(height: 20),
                  const Text(
                    "Filtres",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 20),

                  // Recherche
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "Rechercher...",
                      prefixIcon: const Icon(Icons.search, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onChanged: (v) => tempSearch = v.isNotEmpty ? v : null,
                  ),
                  const SizedBox(height: 16),

                  // Catégories
                  const Text(
                    "Categorie",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _categories.map((cat) {
                      final isSelected = tempCategory == cat;
                      return ChoiceChip(
                        label: Text(
                          cat == 'Tous' ? 'Tous' : cat,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: isSelected,
                        onSelected: (_) =>
                            setModalState(() => tempCategory = cat),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: AppColors.white,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey.shade300,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Genres
                  const Text(
                    "Genre",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _genres.map((genre) {
                      final isSelected = tempGenre == genre;
                      return ChoiceChip(
                        label: Text(
                          genre == 'Tous' ? 'Tous' : genre,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: isSelected,
                        onSelected: (_) =>
                            setModalState(() => tempGenre = genre),
                        selectedColor: AppColors.secondary,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.textDark
                              : AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: AppColors.white,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.secondary
                              : Colors.grey.shade300,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Prix max
                  TextField(
                    controller: prixController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Prix max (FCFA)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onChanged: (v) => tempPrixMax = v.isNotEmpty ? v : null,
                  ),
                  const SizedBox(height: 12),

                  // Tendance
                  SwitchListTile(
                    title: const Text(
                      "Tendances uniquement",
                      style: TextStyle(fontSize: 13),
                    ),
                    value: tempTendance,
                    onChanged: (v) => setModalState(() => tempTendance = v),
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              tempCategory = 'Tous';
                              tempGenre = 'Tous';
                              tempSearch = null;
                              tempPrixMax = null;
                              tempTendance = false;
                              searchController.clear();
                              prixController.clear();
                            });
                          },
                          child: const Text("Reinitialiser"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            setState(() {
                              _selectedCategory = tempCategory;
                              _selectedGenre = tempGenre;
                              _searchQuery = tempSearch;
                              _prixMax = tempPrixMax;
                              _tendanceOnly = tempTendance;
                            });
                            _loadCatalogue();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Appliquer",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ========================================================
  // AJOUT / MODIFICATION MODELE DIALOG
  // ========================================================
  void _showAddModelDialog({Map<String, dynamic>? existingModel}) {
    final isEdit = existingModel != null;
    final titreController = TextEditingController(
      text: isEdit ? (existingModel['titre'] ?? '') : '',
    );
    final descController = TextEditingController(
      text: isEdit ? (existingModel['description'] ?? '') : '',
    );
    final prixController = TextEditingController(
      text: isEdit ? (existingModel['prix_de_base']?.toString() ?? '') : '',
    );
    final delaiController = TextEditingController(
      text: isEdit
          ? (existingModel['delai_execution_jours']?.toString() ?? '7')
          : '7',
    );
    String categorie = isEdit
        ? (existingModel['categorie'] ?? 'traditionnel')
        : 'traditionnel';
    String genre = isEdit ? (existingModel['genre'] ?? 'mixte') : 'mixte';
    List<File> images = [];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text(isEdit ? "Modifier le modele" : "Ajouter un modele"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // PHOTOS
                  SizedBox(
                    height: 110,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ...images.map(
                            (img) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                      img,
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () => setDialogState(
                                        () => images.remove(img),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(
                                source: ImageSource.gallery,
                              );
                              if (picked != null) {
                                setDialogState(
                                  () => images.add(File(picked.path)),
                                );
                              }
                            },
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Icon(
                                isEdit
                                    ? Icons.add_photo_alternate
                                    : Icons.add_a_photo,
                                size: 30,
                                color: AppColors.textLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: titreController,
                    decoration: const InputDecoration(labelText: "Titre"),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: "Description"),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: prixController,
                    decoration: const InputDecoration(labelText: "Prix (FCFA)"),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: delaiController,
                    decoration: const InputDecoration(
                      labelText: "Delai (jours)",
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: categorie,
                    items: ['traditionnel', 'moderne', 'pagne', 'bazin']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setDialogState(() => categorie = v!),
                    decoration: const InputDecoration(labelText: "Categorie"),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: genre,
                    items: ['femme', 'homme', 'enfant', 'mixte']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) => setDialogState(() => genre = v!),
                    decoration: const InputDecoration(labelText: "Genre"),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Annuler"),
              ),
              ElevatedButton(
                onPressed: () async {
                  bool success = false;
                  if (isEdit) {
                    success = await ApiService.updateModele(
                      token: widget.userToken!,
                      modeleId: existingModel['id'],
                      titre: titreController.text,
                      description: descController.text,
                      prixDeBase: double.tryParse(prixController.text) ?? 0,
                      categorie: categorie,
                      genre: genre,
                      delaiExecutionJours: int.tryParse(delaiController.text),
                    );
                    if (success && images.isNotEmpty) {
                      for (final img in images) {
                        await ApiService.addImageToModele(
                          token: widget.userToken!,
                          modeleId: existingModel['id'],
                          imageFile: img,
                        );
                      }
                    }
                  } else {
                    final data = await ApiService.createModeleWithImages(
                      token: widget.userToken!,
                      titre: titreController.text,
                      description: descController.text,
                      prixDeBase: double.tryParse(prixController.text) ?? 0,
                      categorie: categorie,
                      genre: genre,
                      delaiExecutionJours: int.tryParse(delaiController.text),
                      images: images,
                    );
                    success = data != null;
                  }

                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? (isEdit ? "Modele mis a jour" : "Modele cree")
                              : "Erreur",
                        ),
                        backgroundColor: success ? Colors.green : Colors.red,
                      ),
                    );
                  }
                  if (success) _loadCatalogue();
                },
                child: Text(isEdit ? "Modifier" : "Creer"),
              ),
            ],
          );
        },
      ),
    );
  }

  // ========================================================
  // BUILD
  // ========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Barre filtres actifs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Bouton Filtres
                InkWell(
                  onTap: _showFilterSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.tune, size: 18, color: AppColors.primary),
                        SizedBox(width: 6),
                        Text(
                          "Filtres",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // Bouton Ajouter
                InkWell(
                  onTap: _showAddModelDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add, size: 18, color: Colors.white),
                        SizedBox(width: 6),
                        Text(
                          "Ajouter",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Chips des filtres actifs
          if (_selectedCategory != 'Tous' ||
              _selectedGenre != 'Tous' ||
              _tendanceOnly)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (_selectedCategory != 'Tous')
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Chip(
                        label: Text(
                          _selectedCategory,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                        backgroundColor: AppColors.primary,
                        deleteIcon: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                        onDeleted: () {
                          setState(() => _selectedCategory = 'Tous');
                          _loadCatalogue();
                        },
                      ),
                    ),
                  if (_selectedGenre != 'Tous')
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Chip(
                        label: Text(
                          _selectedGenre,
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor: AppColors.secondary.withValues(
                          alpha: 0.3,
                        ),
                        deleteIcon: const Icon(Icons.close, size: 14),
                        onDeleted: () {
                          setState(() => _selectedGenre = 'Tous');
                          _loadCatalogue();
                        },
                      ),
                    ),
                  if (_tendanceOnly)
                    Chip(
                      label: const Text(
                        "Tendances",
                        style: TextStyle(fontSize: 11, color: Colors.white),
                      ),
                      backgroundColor: Colors.red.shade400,
                      deleteIcon: const Icon(
                        Icons.close,
                        size: 14,
                        color: Colors.white,
                      ),
                      onDeleted: () {
                        setState(() => _tendanceOnly = false);
                        _loadCatalogue();
                      },
                    ),
                ],
              ),
            ),

          // Grille
          Expanded(
            child: FutureBuilder<List<dynamic>?>(
              future: _catalogueFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snapshot.hasError || snapshot.data == null) {
                  return const Center(child: Text("Erreur de chargement."));
                }
                final items = snapshot.data!;
                if (items.isEmpty) {
                  return const Center(child: Text("Aucun modele trouve."));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) =>
                      _buildCatalogueCard(items[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogueCard(Map<String, dynamic> item) {
    final images = item["images"] as List<dynamic>? ?? [];

    return GestureDetector(
      onTap: () => _openModelDetail(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image avec auto-defilement
            Expanded(
              child: images.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: _CatalogueImageCarousel(
                        images: images
                            .map((img) => img["image"].toString())
                            .toList(),
                      ),
                    )
                  : Container(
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

            // Infos
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item["categorie"] ?? "",
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item["titre"] ?? "",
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
                        "${item["prix_de_base"] ?? "0"} F",
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      if (item["est_tendance"] == true)
                        const Icon(
                          Icons.trending_up,
                          color: AppColors.secondary,
                          size: 18,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================================
  // DETAIL MODELE AVEC CARROUSEL LATERAL
  // ========================================================
  void _openModelDetail(Map<String, dynamic> item) {
    final images = item["images"] as List<dynamic>? ?? [];
    final imageUrls = images.map((img) => img["image"].toString()).toList();
    final PageController _pageController = PageController();
    int _currentPage = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        // ← Renomme ici
        return StatefulBuilder(
          builder: (stateBuilderContext, setModalState) {
            // ← Renomme ici
            return DraggableScrollableSheet(
              initialChildSize: 0.85,
              maxChildSize: 0.95,
              minChildSize: 0.4,
              expand: false,
              builder: (scrollContext, scrollController) {
                // ← Renomme ici
                return SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Indicateur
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

                        // Carrousel photos
                        if (imageUrls.isNotEmpty) ...[
                          SizedBox(
                            height: 280,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: imageUrls.length,
                              onPageChanged: (index) =>
                                  setModalState(() => _currentPage = index),
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    image: DecorationImage(
                                      image: NetworkImage(imageUrls[index]),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Points
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              imageUrls.length,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: _currentPage == index ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _currentPage == index
                                      ? AppColors.primary
                                      : Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Infos
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item["titre"] ?? "",
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Badges
                              Wrap(
                                spacing: 8,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      item["categorie"] ?? "",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  if (item["genre"] != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary.withValues(
                                          alpha: 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        item["genre"] ?? "",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                  if (item["est_tendance"] == true)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.trending_up,
                                            size: 14,
                                            color: Colors.red.shade600,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            "Tendance",
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.red.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Prix
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0FDF4),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.15,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  "${_formatPrice(item["prix_de_base"])} FCFA",
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Boutons Modifier / Supprimer
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        Navigator.pop(
                                          bottomSheetContext,
                                        ); // ← bottomSheetContext
                                        _showAddModelDialog(
                                          existingModel: item,
                                        );
                                      },
                                      icon: const Icon(Icons.edit, size: 16),
                                      label: const Text(
                                        "Modifier",
                                        style: TextStyle(fontSize: 13),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        side: const BorderSide(
                                          color: AppColors.primary,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context:
                                              bottomSheetContext, // ← bottomSheetContext
                                          builder: (ctx) => AlertDialog(
                                            title: const Text("Supprimer ?"),
                                            content: const Text(
                                              "Cette action est irreversible.",
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx, false),
                                                child: const Text("Annuler"),
                                              ),
                                              ElevatedButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx, true),
                                                style: ElevatedButton.styleFrom(
                                                  foregroundColor: Colors.white,
                                                  backgroundColor: Colors.red,
                                                ),
                                                child: const Text("Supprimer"),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          Navigator.pop(
                                            bottomSheetContext,
                                          ); // ← bottomSheetContext
                                          final success =
                                              await ApiService.deleteModele(
                                                token: widget.userToken!,
                                                modeleId: item['id'],
                                              );
                                          if (success && mounted)
                                            _loadCatalogue();
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 16,
                                      ),
                                      label: const Text(
                                        "Supprimer",
                                        style: TextStyle(fontSize: 13),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        backgroundColor: Colors.red,
                                        side: const BorderSide(
                                          color: Colors.red,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Description
                              const Text(
                                "Description",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item["description"] ?? "Aucune description",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textLight,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Délai
                              if (item["delai_execution_jours"] != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9FAFB),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.timer_outlined,
                                        size: 18,
                                        color: AppColors.textLight,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "Delai de confection : ${item["delai_execution_jours"]} jours",
                                        style: const TextStyle(
                                          color: AppColors.textLight,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 20),
                              // Fermer
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(
                                    bottomSheetContext,
                                  ), // ← bottomSheetContext
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.textLight,
                                    side: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  child: const Text(
                                    "Fermer",
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// ========================================================
// WIDGET CARROUSEL AVEC AUTO-DEFILEMENT 2 SECONDES
// ========================================================
class _CatalogueImageCarousel extends StatefulWidget {
  final List<String> images;
  const _CatalogueImageCarousel({required this.images});

  @override
  State<_CatalogueImageCarousel> createState() =>
      _CatalogueImageCarouselState();
}

class _CatalogueImageCarouselState extends State<_CatalogueImageCarousel> {
  late PageController _controller;
  Timer? _timer;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: 0);
    if (widget.images.length > 1) {
      _startAutoScroll();
    }
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      _current++;
      _controller.animateToPage(
        _current,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: 999, // boucle infinie
          onPageChanged: (i) => _current = i,
          itemBuilder: (context, index) {
            final i = index % widget.images.length;
            return Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(widget.images[i]),
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        ),
        if (widget.images.length > 1)
          Positioned(
            bottom: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "${widget.images.length}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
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
