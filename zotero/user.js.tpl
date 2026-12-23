// Portable Zotero user preferences (generated from dotfiles/zotero/user.js.tpl).
// Applied automatically on Zotero startup; __HOME__ is substituted by zotero/setup.sh.

// --- Core Zotero & Paths ---
user_pref("extensions.zotero.useDataDir", true);
user_pref("extensions.zotero.dataDir", "__HOME__/Zotero");
user_pref("extensions.zotero.baseAttachmentPath", "__HOME__/ZoteroFiles");
user_pref("extensions.zotero.saveRelativeAttachmentPath", true);
user_pref("extensions.zotero.fileHandler.pdf", "system");
user_pref("extensions.zotero.automaticTags", false);
user_pref("extensions.zotero.import.createCollection", true);
user_pref("extensions.zotero.import.fileHandling", "store");
user_pref("extensions.zotero.purge.tags", true);
user_pref("extensions.zotero.export.bibliographySettings", "{\"mode\":\"bibliography\",\"method\":\"save-as-rtf\"}");
user_pref("extensions.zotero.sync.server.username", "Irfrit");
user_pref("extensions.zotero.sync.storage.enabled", false);
user_pref("extensions.zotero.sync.storage.groups.enabled", false);

// --- Better BibTeX ---
user_pref("extensions.zotero.translators.better-bibtex.baseAttachmentPath", "__HOME__/ZoteroFiles");
user_pref("extensions.zotero.translators.better-bibtex.bibtexURL", "url");
user_pref("extensions.zotero.translators.better-bibtex.citekeyFormat", "auth.lower + shorttitle(3, 3) + year");
user_pref("extensions.zotero.translators.better-bibtex.citekeyFormatEditing", "auth.lower + shorttitle(3, 3) + year");
user_pref("extensions.zotero.translators.better-bibtex.fillKeyAfter", 1);
user_pref("extensions.zotero.translators.better-bibtex.path.git", "/usr/bin/git");
user_pref("extensions.zotero.translators.better-bibtex.platform", "lin");
user_pref("extensions.zotero.translators.better-bibtex.skipFields", "abstract,file,keywords");

// --- Zotero Attanger (linked PDFs in ~/ZoteroFiles) ---
user_pref("extensions.zotero.zoteroattanger.destDir", "__HOME__/ZoteroFiles");
user_pref("extensions.zotero.zoteroattanger.syncAttachmentTitle", true);
user_pref("extensions.zotero.zoteroattanger.workMode", "linked");

// --- Better Notes (Knowledge4Zotero) ---
user_pref("extensions.zotero.Knowledge4Zotero.templateKeys", "[\"[QuickInsertV3]\",\"[QuickImportV2]\",\"[QuickNoteV5]\",\"[ExportMDFileNameV2]\",\"[ExportMDFileHeaderV2]\",\"[ExportMDFileContent]\",\"[ExportLatexFileContent]\"]");
user_pref("extensions.zotero.Knowledge4Zotero.template.[ExportLatexFileContent]", "\"${{\\n  return latexContent;\\n}}$\"");
user_pref("extensions.zotero.Knowledge4Zotero.template.[ExportMDFileContent]", "\"${{\\n  return mdContent;\\n}}$\"");
user_pref("extensions.zotero.Knowledge4Zotero.template.[ExportMDFileHeaderV2]", "\"${{\\n  let header = {};\\n  header.tags = noteItem.getTags().map((_t) => _t.tag);\\n  header.parent = noteItem.parentItem\\n    ? noteItem.parentItem.getField(\\\"title\\\")\\n    : \\\"\\\";\\n  header.collections = (\\n    await Zotero.Collections.getCollectionsContainingItems([\\n      (noteItem.parentItem || noteItem).id,\\n    ])\\n  ).map((c) => c.name);\\n  return JSON.stringify(header);\\n}}$\"");
user_pref("extensions.zotero.Knowledge4Zotero.template.[ExportMDFileNameV2]", "\"${(noteItem.getNoteTitle ? noteItem.getNoteTitle().replace(/[/\\\\\\\\?%*:|\\\"<> ]/g, \\\"-\\\") + \\\"-\\\" : \\\"\\\")}${noteItem.key}.md\"");
user_pref("extensions.zotero.Knowledge4Zotero.template.[QuickImportV2]", "\"<blockquote>\\n${{\\n  return await Zotero.BetterNotes.api.convert.link2html(link, {noteItem, dryRun: _env.dryRun});\\n}}$\\n</blockquote>\"");
user_pref("extensions.zotero.Knowledge4Zotero.template.[QuickInsertV3]", "\"// @use-markdown\\n[${linkText}](${link})\"");
user_pref("extensions.zotero.Knowledge4Zotero.template.[QuickNoteV5]", "\"${{\\n  let res = \\\"\\\";\\n  if (annotationItem.annotationComment) {\\n    res += await Zotero.BetterNotes.api.convert.md2html(\\n      annotationItem.annotationComment\\n    );\\n  }\\n  res += await Zotero.BetterNotes.api.convert.annotations2html([annotationItem], {noteItem, ignoreComment: true});\\n  return res;\\n}}$\"");

// --- PDFerret & Custom PDF Resolvers ---
user_pref("extensions.zotero.findPDFs.resolvers", "[{\"name\":\"Sci-Hub\",\"method\":\"GET\",\"url\":\"https://sci-hub.ru/{doi}\",\"mode\":\"html\",\"selector\":\"embed[type=\\\"application/pdf\\\"], #pdf, object[data*=\\\".pdf\\\"], iframe[src*=\\\".pdf\\\"]\",\"attribute\":\"src\",\"automatic\":true,\"pdferretManaged\":true},{\"name\":\"Anna's Archive SciDB\",\"method\":\"GET\",\"url\":\"https://annas-archive.gl/scidb/{doi}/\",\"mode\":\"html\",\"selector\":\"a[href$=\\\".pdf\\\"]\",\"attribute\":\"href\",\"automatic\":true,\"pdferretManaged\":true}]");
user_pref("extensions.zotero.pdferret.active_provider", "scihub");
user_pref("extensions.zotero.pdferret.automatic_pdf_download", true);
user_pref("extensions.zotero.scipdfresolvers", "[{\"name\":\"Sci-Hub\",\"method\":\"GET\",\"url\":\"https://sci-hub.ru/{doi}\",\"mode\":\"html\",\"selector\":\"#pdf\",\"attribute\":\"src\",\"automatic\":true}]");

// --- LGFetcher ---
user_pref("extensions.lgfetcher.formats.djvu", true);
user_pref("extensions.lgfetcher.formats.epub", true);
user_pref("extensions.lgfetcher.formats.mobi", true);
user_pref("extensions.lgfetcher.formats.pdf", true);
user_pref("extensions.lgfetcher.mirrors", "https://libgen.li\nhttps://libgen.la\nhttps://libgen.gl\nhttps://libgen.bz\nhttps://libgen.vg\nhttps://libgen.is");

// --- Zotero MCP Plugin ---
user_pref("extensions.zotero.zotero-mcp-plugin.ai.maxTokens", 10000);
user_pref("extensions.zotero.zotero-mcp-plugin.content.mode", "standard");
user_pref("extensions.zotero.zotero-mcp-plugin.custom.enableCompression", true);
user_pref("extensions.zotero.zotero-mcp-plugin.custom.includeWebpage", true);
user_pref("extensions.zotero.zotero-mcp-plugin.custom.keywordCount", 5);
user_pref("extensions.zotero.zotero-mcp-plugin.custom.maxAnnotationsPerRequest", 50);
user_pref("extensions.zotero.zotero-mcp-plugin.custom.maxAttachments", 10);
user_pref("extensions.zotero.zotero-mcp-plugin.custom.maxContentLength", 3000);
user_pref("extensions.zotero.zotero-mcp-plugin.custom.maxNotes", 15);
user_pref("extensions.zotero.zotero-mcp-plugin.custom.searchItemLimit", 100);
user_pref("extensions.zotero.zotero-mcp-plugin.custom.smartTruncateLength", 200);
user_pref("extensions.zotero.zotero-mcp-plugin.semantic.autoUpdate", false);
user_pref("extensions.zotero.zotero-mcp-plugin.semantic.enabled", false);
user_pref("extensions.zotero.zotero-mcp-plugin.text.preserveEmphasis", false);
user_pref("extensions.zotero.zotero-mcp-plugin.text.preserveFormatting", true);
user_pref("extensions.zotero.zotero-mcp-plugin.text.preserveHeadings", true);
user_pref("extensions.zotero.zotero-mcp-plugin.text.preserveLists", true);
user_pref("extensions.zotero.zotero-mcp-plugin.ui.includeMetadata", true);

// --- Zotero Reading List ---
user_pref("extensions.zotero.zotero-reading-list.clear-status-keyboard-shortcut", "1:0");
user_pref("extensions.zotero.zotero-reading-list.enable-keyboard-shortcuts", true);
user_pref("extensions.zotero.zotero-reading-list.keyboard-shortcuts", "1:1;1:2;1:3;1:4;1:5");
user_pref("extensions.zotero.zotero-reading-list.label-items-when-opening-file", true);
user_pref("extensions.zotero.zotero-reading-list.label-new-items", "New");
user_pref("extensions.zotero.zotero-reading-list.readstatuscolumn-format-header-showicon", false);
user_pref("extensions.zotero.zotero-reading-list.read-status-format", 0);
user_pref("extensions.zotero.zotero-reading-list.status-change-on-open-item-list", "New;To Read|In Progress;In Progress");
user_pref("extensions.zotero.zotero-reading-list.statuses-and-icons-list", "New;To Read;In Progress;Read;Dropped|⭐;📙;📖;📗;📕");
user_pref("extensions.zotero.zotero-reading-list.tag-synchronisation", false);
user_pref("extensions.zotero.zotero-reading-list.tag-synchronisation-format", 0);

// --- Add-on Market ---
user_pref("extensions.zotero.zoteroaddons.source", "source-auto");
