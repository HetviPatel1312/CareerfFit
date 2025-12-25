import os
import re

def replace_google_fonts_in_file(filepath):
    """Replace GoogleFonts with AppFonts in a Dart file"""
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original_content = content
        
        # Replace import statement
        content = re.sub(
            r"import 'package:google_fonts/google_fonts\.dart';",
            "import 'package:career_pathway/utils/app_fonts.dart';",
            content
        )
        
        # Replace GoogleFonts with AppFonts
        content = content.replace('GoogleFonts.', 'AppFonts.')
        
        # Only write if changes were made
        if content != original_content:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"✓ Updated: {filepath}")
            return True
        return False
    except Exception as e:
        print(f"✗ Error processing {filepath}: {e}")
        return False

def main():
    """Find and update all Dart files using GoogleFonts"""
    lib_dir = os.path.join(os.path.dirname(__file__), 'lib')
    updated_count = 0
    
    for root, dirs, files in os.walk(lib_dir):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                if replace_google_fonts_in_file(filepath):
                    updated_count += 1
    
    print(f"\n✓ Updated {updated_count} files")
    print("Google Fonts has been replaced with AppFonts (system fonts)")

if __name__ == '__main__':
    main()
