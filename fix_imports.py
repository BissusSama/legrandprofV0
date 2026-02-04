#!/usr/bin/env python3
"""
Script de correction automatique pour LeGrandProf
Ce script remplace tous les imports parent_app par legrandprof
"""

import os
import re
from pathlib import Path

def replace_imports_in_file(file_path):
    """Remplace les imports dans un fichier"""
    try:
        with open(file_path, 'r', encoding='utf-8') as file:
            content = file.read()
        
        # Sauvegarder l'original
        original_content = content
        
        # Remplacements
        replacements = {
            "package:parent_app/": "package:legrandprof/",
        }
        
        for old, new in replacements.items():
            content = content.replace(old, new)
        
        # Écrire seulement si modifié
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8') as file:
                file.write(content)
            print(f"✅ Corrigé: {file_path}")
            return True
        else:
            print(f"⏭️  Déjà correct: {file_path}")
            return False
            
    except Exception as e:
        print(f"❌ Erreur sur {file_path}: {e}")
        return False

def find_dart_files(directory):
    """Trouve tous les fichiers .dart dans le répertoire"""
    dart_files = []
    for root, dirs, files in os.walk(directory):
        # Ignorer certains dossiers
        if '.dart_tool' in root or 'build' in root:
            continue
        for file in files:
            if file.endswith('.dart'):
                dart_files.append(os.path.join(root, file))
    return dart_files

def main():
    """Fonction principale"""
    print("🔧 Script de correction LeGrandProf")
    print("=" * 50)
    
    # Trouver le dossier lib
    lib_path = Path.cwd() / 'lib'
    
    if not lib_path.exists():
        print("❌ Erreur: Dossier 'lib' non trouvé!")
        print("   Assurez-vous d'exécuter ce script depuis la racine de votre projet Flutter.")
        return
    
    print(f"📁 Recherche des fichiers dans: {lib_path}")
    
    # Trouver tous les fichiers Dart
    dart_files = find_dart_files(lib_path)
    
    if not dart_files:
        print("❌ Aucun fichier .dart trouvé!")
        return
    
    print(f"📄 {len(dart_files)} fichiers .dart trouvés")
    print()
    
    # Corriger chaque fichier
    corrected_count = 0
    for file_path in dart_files:
        if replace_imports_in_file(file_path):
            corrected_count += 1
    
    print()
    print("=" * 50)
    print(f"✨ Terminé! {corrected_count} fichiers corrigés.")
    print()
    print("📋 Prochaines étapes:")
    print("   1. Exécutez: flutter clean")
    print("   2. Exécutez: flutter pub get")
    print("   3. Exécutez: flutter run")

if __name__ == "__main__":
    main()
