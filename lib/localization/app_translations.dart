import 'package:get/get.dart';

import 'auth_french.dart';
import 'catalog_french.dart';
import 'scanner_french.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en': const {},
        'fr': {
          ...catalogFrench,
          ...scannerFrench,
          ...authFrench,
          'Account': 'Compte',
          'Guest User': 'Invité',
          'Language': 'Langue',
          'Edit Profile': 'Modifier le profil',
          'Privacy Policy': 'Politique de confidentialité',
          'Support': 'Assistance',
          'Close': 'Fermer',
          'Copy email': 'Copier l’adresse e-mail',
          'Support email copied': 'Adresse d’assistance copiée',
          'Logout': 'Se déconnecter',
          'Are you sure you want to logout?': 'Voulez-vous vous déconnecter ?',
          'Select Language': 'Choisir une langue',
          'Apply': 'Appliquer',
          'Cancel': 'Annuler',
          'Products verified': 'Produits vérifiés',
          'Flagged': 'Signalés',
          'Order verified medicines from licensed partner pharmacies.':
              'Commandez des médicaments vérifiés auprès de pharmacies partenaires agréées.',
          'Learn more': 'En savoir plus',
          'How it works': 'Comment ça marche',
          '1. Scan': '1. Scanner',
          'QR code or barcode on the pack': 'QR code ou code-barres sur l’emballage',
          '2. Verify': '2. Vérifier',
          'Source checked in the registry': 'Source vérifiée dans le registre',
          '3. Trace': '3. Retracer',
          'See its path from the maker to you': 'Suivez son parcours du fabricant jusqu’à vous',
          'See all': 'Voir tout',
          'Cardiologist': 'Cardiologue',
          'Dermatologist': 'Dermatologue',
          'Suspicious product?': 'Produit suspect ?',
          'Report it in a few taps.': 'Signalez-le en quelques gestes.',
          'Report': 'Signaler',
          'E-pharmacy is on its way': 'L’e-pharmacie arrive',
          'We are building it with licensed partner pharmacies. Soon you will be able to:':
              'Nous développons ce service avec des pharmacies partenaires agréées. Bientôt, vous pourrez effectuer ces démarches.',
          'Book a doctor and get an e-prescription':
              'Prendre rendez-vous avec un médecin et obtenir une ordonnance électronique',
          'Check the source of your medicine before ordering':
              'Vérifier la provenance de votre médicament avant de commander',
          'Order from a partner pharmacy': 'Commander auprès d’une pharmacie partenaire',
          'Got it': 'Compris',
          'Report a product': 'Signaler un produit',
          'Tell us what you found. Our team will review your report.':
              'Décrivez ce que vous avez constaté. Notre équipe examinera votre signalement.',
          'Your email': 'Votre adresse e-mail',
          'What is the problem?': 'Quel est le problème ?',
          'Describe the product and what looks suspicious':
              'Décrivez le produit et ce qui vous semble suspect',
          'Please describe the problem.': 'Décrivez le problème.',
          'Photo': 'Photo',
          '(optional)': '(facultatif)',
          'Attach a photo': 'Joindre une photo',
          'Remove photo': 'Retirer la photo',
          'Choose a JPEG, PNG or WebP photo under 5 MB.':
              'Choisissez une image JPEG, PNG ou WebP de moins de 5 Mo.',
          'Send report': 'Envoyer le signalement',
        },
      };
}
