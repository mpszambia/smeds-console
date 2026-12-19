#!/usr/bin/env python3
"""
Document Converter - Converts Word (.docx) and PowerPoint (.pptx) files to Markdown
"""

import os
import sys
from pathlib import Path

try:
    from docx import Document
    from pptx import Presentation
except ImportError as e:
    print(f"Error: Required library not found: {e}")
    print("Install with: python -m pip install python-docx python-pptx")
    sys.exit(1)


def convert_docx_to_markdown(docx_path, output_path):
    """Convert a Word document to Markdown format"""
    print(f"Converting: {docx_path}")

    try:
        doc = Document(docx_path)
        markdown_content = []

        # Document title from filename
        filename = Path(docx_path).stem
        markdown_content.append(f"# {filename}\n")
        markdown_content.append(f"*Converted from: {Path(docx_path).name}*\n")
        markdown_content.append("---\n\n")

        # Process paragraphs
        for para in doc.paragraphs:
            text = para.text.strip()
            if not text:
                markdown_content.append("\n")
                continue

            # Detect heading levels
            if para.style.name.startswith('Heading'):
                level = para.style.name.replace('Heading ', '').strip()
                if level.isdigit():
                    markdown_content.append(f"{'#' * int(level)} {text}\n\n")
                else:
                    markdown_content.append(f"## {text}\n\n")
            elif para.style.name == 'Title':
                markdown_content.append(f"# {text}\n\n")
            elif para.style.name.startswith('List'):
                markdown_content.append(f"- {text}\n")
            else:
                markdown_content.append(f"{text}\n\n")

        # Process tables
        if doc.tables:
            markdown_content.append("\n## Tables\n\n")
            for i, table in enumerate(doc.tables, 1):
                markdown_content.append(f"### Table {i}\n\n")

                # Process table rows
                for row_idx, row in enumerate(table.rows):
                    cells = [cell.text.strip() for cell in row.cells]
                    markdown_content.append("| " + " | ".join(cells) + " |\n")

                    # Add header separator after first row
                    if row_idx == 0:
                        markdown_content.append("| " + " | ".join(["---"] * len(cells)) + " |\n")

                markdown_content.append("\n")

        # Write output
        with open(output_path, 'w', encoding='utf-8') as f:
            f.writelines(markdown_content)

        print(f"[OK] Created: {output_path}")
        return True

    except Exception as e:
        print(f"[ERROR] Error converting {docx_path}: {e}")
        return False


def convert_pptx_to_markdown(pptx_path, output_path):
    """Convert a PowerPoint presentation to Markdown format"""
    print(f"Converting: {pptx_path}")

    try:
        prs = Presentation(pptx_path)
        markdown_content = []

        # Presentation title from filename
        filename = Path(pptx_path).stem
        markdown_content.append(f"# {filename}\n")
        markdown_content.append(f"*Converted from: {Path(pptx_path).name}*\n")
        markdown_content.append("---\n\n")

        # Process slides
        for slide_num, slide in enumerate(prs.slides, 1):
            markdown_content.append(f"## Slide {slide_num}\n\n")

            # Extract text from all shapes
            for shape in slide.shapes:
                if hasattr(shape, "text") and shape.text.strip():
                    text = shape.text.strip()

                    # First text block is usually the title
                    if slide_num == 1 or (hasattr(shape, 'placeholder_format') and
                                         shape.placeholder_format.type == 1):  # Title placeholder
                        markdown_content.append(f"### {text}\n\n")
                    else:
                        # Check if it's a bullet point
                        if text.startswith('•') or text.startswith('-'):
                            markdown_content.append(f"- {text.lstrip('•- ')}\n")
                        else:
                            markdown_content.append(f"{text}\n\n")

                # Extract table data if present
                if shape.has_table:
                    table = shape.table
                    markdown_content.append("\n**Table:**\n\n")

                    for row_idx, row in enumerate(table.rows):
                        cells = [cell.text.strip() for cell in row.cells]
                        markdown_content.append("| " + " | ".join(cells) + " |\n")

                        if row_idx == 0:
                            markdown_content.append("| " + " | ".join(["---"] * len(cells)) + " |\n")

                    markdown_content.append("\n")

            markdown_content.append("\n---\n\n")

        # Write output
        with open(output_path, 'w', encoding='utf-8') as f:
            f.writelines(markdown_content)

        print(f"[OK] Created: {output_path}")
        return True

    except Exception as e:
        print(f"[ERROR] Error converting {pptx_path}: {e}")
        return False


def main():
    """Main conversion function"""
    # Get the script directory
    script_dir = Path(__file__).parent

    # Documents to convert
    documents = [
        ("Outgrower Scheme Configuration Process.docx", "Outgrower-Scheme-Configuration-Process.md"),
        ("Configuring an Input Supply Contract on a Scheme.pptx", "Configuring-Input-Supply-Contract-on-Scheme.md"),
        ("Distribution Contract Registration.docx", "Distribution-Contract-Registration.md"),
        ("Scheme Dashboard.docx", "Scheme-Dashboard.md"),
        ("Scheme Farmers View with Dashboard.docx", "Scheme-Farmers-View-with-Dashboard.md"),
        ("Scheme Locations View with Dashboard.docx", "Scheme-Locations-View-with-Dashboard.md"),
    ]

    print("=" * 70)
    print("Document to Markdown Converter")
    print("=" * 70)
    print()

    success_count = 0
    fail_count = 0

    for source_file, output_file in documents:
        source_path = script_dir / source_file
        output_path = script_dir / output_file

        if not source_path.exists():
            print(f"[SKIP] File not found: {source_file}")
            fail_count += 1
            continue

        # Determine file type and convert
        if source_file.endswith('.docx'):
            success = convert_docx_to_markdown(str(source_path), str(output_path))
        elif source_file.endswith('.pptx'):
            success = convert_pptx_to_markdown(str(source_path), str(output_path))
        else:
            print(f"[SKIP] Unsupported file type: {source_file}")
            success = False

        if success:
            success_count += 1
        else:
            fail_count += 1

        print()

    # Summary
    print("=" * 70)
    print(f"Conversion complete: {success_count} succeeded, {fail_count} failed")
    print("=" * 70)


if __name__ == "__main__":
    main()
