# ITGlue Document Restructurer

This PowerShell script (`restructure_itglue_documents.ps1`) is designed to reorganize and clean up ITGlue exported documents. It transforms the flat export structure into a more organized, folder-based hierarchy organized by Organization, and rewrites internal links to point to local attachments.

## Features

- **Organization-based Structure**: Creates a folder for each Organization found in the export.
- **Attachment Handling**: Moves and renames attachments to a dedicated `attachments` subfolder within each Organization's directory.
- **Link Rewriting**:Updates HTML content to point to the new local attachment paths, ensuring document integrity offline.
- **Archived Document Filtering**: Automatically skips documents marked as archived.

## Prerequisites

- **PowerShell**: The script is written in PowerShell.
- **ITGlue Export**: You need the raw export from ITGlue containing:
    - `documents.csv`: The main CSV file containing document metadata and content.
    - `attachments/documents`: The directory containing the raw attachment files.

## Usage

1.  Place the script in the root directory of your ITGlue export (where `documents.csv` is located).
2.  Run the script:

    ```powershell
    .\restructure_itglue_documents.ps1
    ```

3.  The script will perform two phases:
    -   **Phase 1**: Copies physical files and builds a mapping of old IDs to new paths.
    -   **Phase 2**: Generates HTML files for each document and rewrites the links within the content.

## Output

The script creates a new directory called `documents_restructured` with the following structure:

```text
documents_restructured/
└── [Organization Name]/
    ├── [Document Name].html
    └── attachments/
        └── [Document Name].[extension]
```

## CSV Requirements

The `documents.csv` file must contain at least the following headers:
- `id`
- `organization`
- `name`
- `content`
- `archived`

## License

Free to use and modify.
