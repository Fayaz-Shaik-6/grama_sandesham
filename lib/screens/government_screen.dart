// lib/screens/government_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class GovernmentScreen extends StatelessWidget {
  final String lang;

  const GovernmentScreen({
    super.key,
    this.lang = 'en',
  });

  bool get _isTelugu => lang == 'te';

  List<Map<String, dynamic>> get _categories => [
    {
      'icon': 'id',
      'title_en': 'Identity Documents',
      'title_te': 'గుర్తింపు పత్రాలు',
    },
    {
      'icon': 'agri',
      'title_en': 'Agriculture',
      'title_te': 'వ్యవసాయం',
    },
    {
      'icon': 'finance',
      'title_en': 'Financial Aid',
      'title_te': 'ఆర్థిక సహాయం',
    },
    {
      'icon': 'health',
      'title_en': 'Health',
      'title_te': 'ఆరోగ్యం',
    },
    {
      'icon': 'edu',
      'title_en': 'Education',
      'title_te': 'విద్య',
    },
    {
      'icon': 'job',
      'title_en': 'Employment',
      'title_te': 'ఉపాధి',
    },
  ];

  List<Map<String, String>> _links(String category) {
    switch (category) {
      case 'id':
        return [
          {
            'title_en': 'Aadhaar Card',
            'title_te': 'ఆధార్ కార్డు',
            'url': 'https://uidai.gov.in',
          },
          {
            'title_en': 'PAN Card',
            'title_te': 'పాన్ కార్డు',
            'url': 'https://www.onlineservices.nsdl.com',
          },
          {
            'title_en': 'Voter ID',
            'title_te': 'ఓటర్ ID',
            'url': 'https://voters.eci.gov.in',
          },
          {
            'title_en': 'Ration Card (AP)',
            'title_te': 'రేషన్ కార్డు (AP)',
            'url': 'https://epds2.ap.gov.in',
          },
        ];
      case 'agri':
        return [
          {
            'title_en': 'PM Kisan Samman Nidhi',
            'title_te': 'PM కిసాన్ సమ్మాన్ నిధి',
            'url': 'https://pmkisan.gov.in',
          },
          {
            'title_en': 'AP Farmers Portal',
            'title_te': 'AP రైతు పోర్టల్',
            'url': 'https://farmer.ap.gov.in',
          },
          {
            'title_en': 'Crop Insurance',
            'title_te': 'పంట బీమా',
            'url': 'https://pmfby.gov.in',
          },
          {
            'title_en': 'Soil Health Card',
            'title_te': 'నేల ఆరోగ్య కార్డు',
            'url': 'https://soilhealth.dac.gov.in',
          },
        ];
      case 'finance':
        return [
          {
            'title_en': 'YSR Rythu Bharosa',
            'title_te': 'YSR రైతు భరోసా',
            'url': 'https://rythu-bharosa.ap.gov.in',
          },
          {
            'title_en': 'MGNREGA (Job Card)',
            'title_te': 'MGNREGA (జాబ్ కార్డు)',
            'url': 'https://nrega.nic.in',
          },
          {
            'title_en': 'PM Jan Dhan Yojana',
            'title_te': 'PM జన్ ధన్ యోజన',
            'url': 'https://pmjdy.gov.in',
          },
          {
            'title_en': 'AP Social Welfare',
            'title_te': 'AP సామాజిక సంక్షేమం',
            'url': 'https://socialwelfare.ap.gov.in',
          },
        ];
      case 'health':
        return [
          {
            'title_en': 'Aarogyasri (AP)',
            'title_te': 'ఆరోగ్యశ్రీ (AP)',
            'url': 'https://aarogyasri.ap.gov.in',
          },
          {
            'title_en': 'Ayushman Bharat',
            'title_te': 'ఆయుష్మాన్ భారత్',
            'url': 'https://pmjay.gov.in',
          },
          {
            'title_en': 'CoWIN Vaccination',
            'title_te': 'కోవిన్ వ్యాక్సినేషన్',
            'url': 'https://cowin.gov.in',
          },
          {
            'title_en': 'National Health Portal',
            'title_te': 'జాతీయ ఆరోగ్య పోర్టల్',
            'url': 'https://nhp.gov.in',
          },
        ];
      case 'edu':
        return [
          {
            'title_en': 'AP Schools Portal',
            'title_te': 'AP పాఠశాల పోర్టల్',
            'url': 'https://apschools.gov.in',
          },
          {
            'title_en': 'National Scholarship Portal',
            'title_te': 'జాతీయ స్కాలర్‌షిప్ పోర్టల్',
            'url': 'https://scholarships.gov.in',
          },
          {
            'title_en': 'DIKSHA Learning',
            'title_te': 'దీక్ష లెర్నింగ్',
            'url': 'https://diksha.gov.in',
          },
          {
            'title_en': 'Mid Day Meal Scheme',
            'title_te': 'మధ్యాహ్న భోజన పథకం',
            'url': 'https://mdm.nic.in',
          },
        ];
      case 'job':
        return [
          {
            'title_en': 'NCS Job Portal',
            'title_te': 'NCS జాబ్ పోర్టల్',
            'url': 'https://www.ncs.gov.in',
          },
          {
            'title_en': 'AP Employment Exchange',
            'title_te': 'AP ఉద్యోగ కేంద్రం',
            'url': 'https://employment.ap.gov.in',
          },
          {
            'title_en': 'MGNREGA Work',
            'title_te': 'MGNREGA పని',
            'url': 'https://nrega.nic.in',
          },
          {
            'title_en': 'Skill India',
            'title_te': 'స్కిల్ ఇండియా',
            'url': 'https://www.skillindia.gov.in',
          },
        ];
      default:
        return [];
    }
  }

  IconData _getCategoryIcon(String icon) {
    switch (icon) {
      case 'id':
        return Icons.badge;
      case 'agri':
        return Icons.agriculture;
      case 'finance':
        return Icons.account_balance_wallet;
      case 'health':
        return Icons.local_hospital;
      case 'edu':
        return Icons.school;
      case 'job':
        return Icons.work;
      default:
        return Icons.link;
    }
  }

  Color _getCategoryColor(String icon) {
    switch (icon) {
      case 'id':
        return Colors.red.shade700;
      case 'agri':
        return Colors.green.shade700;
      case 'finance':
        return Colors.blue.shade700;
      case 'health':
        return Colors.teal.shade700;
      case 'edu':
        return Colors.orange.shade700;
      case 'job':
        return Colors.purple.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isTelugu ? 'లింక్ తెరవడం సాధ్యం కాలేదు' : 'Could not open link',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isTelugu ? 'ప్రభుత్వ లింకులు' : 'Government Links',
        ),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey.shade100,
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final categoryKey = category['icon'] as String;
          final links = _links(categoryKey);
          final color = _getCategoryColor(categoryKey);
          final icon = _getCategoryIcon(categoryKey);
          final title = _isTelugu
              ? category['title_te'] as String
              : category['title_en'] as String;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              children: links.map((link) {
                final linkTitle = _isTelugu
                    ? link['title_te']!
                    : link['title_en']!;
                return ListTile(
                  leading: Icon(Icons.open_in_new, color: color, size: 18),
                  title: Text(
                    linkTitle,
                    style: const TextStyle(fontSize: 14),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: Colors.grey.shade500,
                  ),
                  onTap: () => _launchUrl(context, link['url']!),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
