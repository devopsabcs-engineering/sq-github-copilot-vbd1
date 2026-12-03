// Génère docs/fr/assets/supports/atelier-infra-fr.pptx et docs/fr/cours/storyboard.md
// à partir de la même structure de données, pour que le deck et son équivalent HTML restent identiques.
import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import PptxGenJS from 'pptxgenjs';

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(scriptDir, '..', '..');
const deckPath = path.join(repoRoot, 'docs', 'fr', 'assets', 'supports', 'atelier-infra-fr.pptx');
const storyboardPath = path.join(repoRoot, 'docs', 'fr', 'cours', 'storyboard.md');

const LANG = 'fr-CA';
const FONT = 'Segoe UI';
const MONO = 'Consolas';
const GENERIC_NAME = 'Atelier GitHub Copilot';
const EXPECTED_SLIDES = 24;

const C = {
  blue: '0F5FA6',
  blueDark: '0B3A63',
  text: '1A1A1A',
  textSec: '404040',
  card: 'EEF4FA',
  border: '8AA9C7',
  codeBg: 'F3F3F3',
  white: 'FFFFFF',
};

// Une entrée par diapositive, dans l'ordre du storyboard de la recherche (24 diapositives).
const slides = [
  {
    slot: '08:30',
    title: 'Résultats du jour',
    objective: 'Annoncer ce que chaque binôme aura prouvé à 16:30.',
    points: [
      'Socle Terraform AVM généré par Copilot, relu et corrigé',
      'Pipeline Validate, Plan, Apply du plan approuvé',
      'Déploiement approuvé par le binôme pair, puis destruction approuvée',
      'Copilot est l\'auteur principal, jamais le décideur',
    ],
    notes: 'Présenter la journée par les preuves attendues, pas par les outils. Faire vérifier la connexion Copilot de chaque binôme pendant cette diapositive.',
    transition: 'Voyons à quoi ressemble la cible et ce que nous déployons réellement.',
  },
  {
    slot: '08:30',
    title: 'Architecture cible et tranche déployable',
    objective: 'Situer la tranche déployée dans une plateforme de données générique.',
    points: [
      'Plateforme de données générique d\'une organisation de santé',
      'Tranche du jour : ADLS Gen2, Key Vault, Log Analytics, diagnostics',
      'Hors périmètre : réseau privé, passerelles, entrepôt, Power BI',
    ],
    flow: ['Demande de tirage', 'Validate', 'Plan sauvegardé', 'Approbation du pair', 'Apply du même plan'],
    diagramDescription: 'Une demande de tirage passe par Validate, produit un plan sauvegardé, attend l\'approbation du binôme pair, puis l\'étape Apply applique ce même plan.',
    notes: 'Insister sur la différence entre architecture cible et tranche déployable. Les éléments hors périmètre figurent dans la feuille de route de production.',
    transition: 'Avant de générer du code, posons les règles de confidentialité.',
  },
  {
    slot: '08:30',
    title: 'IA responsable, confidentialité et données synthétiques',
    objective: 'Fixer ce qui n\'entre jamais dans une invite.',
    points: [
      'Jamais de plan, d\'état, de jeton ni de donnée réelle dans Copilot',
      'Identifiants fictifs TEST-######, courriels @example.org, noms « Fictif »',
      'Une instruction guide l\'assistant ; elle ne remplace pas un contrôle d\'accès',
      'Une personne autorisée décide toujours',
    ],
    notes: 'Rappeler que plans et états peuvent contenir des informations sensibles. Renvoyer à la page Gouvernance du site.',
    transition: 'Voyons comment guider Copilot dans ce dépôt.',
  },
  {
    slot: '08:50',
    title: 'Instructions de dépôt',
    objective: 'Comprendre le rôle de .github/copilot-instructions.md.',
    points: [
      'Langue, conventions et interdits appliqués à chaque demande',
      'Versions figées, enable_telemetry = false, aucun apply local',
      'Chaque réponse se termine par les hypothèses et les contrôles non exécutés',
    ],
    code: '.github/copilot-instructions.md',
    notes: 'Ouvrir le fichier dans VS Code. Souligner que les consignes sont lues par l\'assistant mais ne bloquent rien techniquement.',
    transition: 'Les fichiers d\'invite rendent les demandes de lab reproductibles.',
  },
  {
    slot: '08:50',
    title: 'Fichiers d\'invite versionnés',
    objective: 'Lancer une invite de lab identique pour tous les binômes.',
    points: [
      'Une invite par lab : i1-generer-socle, i2-generer-pipeline, i4-revue-iac',
      'Paramètres explicites : besoin, fichier, cible',
      'Résultats comparables d\'un binôme à l\'autre',
    ],
    code: '.github/prompts/i1-generer-socle.prompt.md',
    notes: 'Montrer la commande /i1-generer-socle dans le clavardage. Indiquer que l\'invite désigne l\'agent à utiliser.',
    transition: 'Ces invites s\'exécutent avec des agents aux outils restreints.',
  },
  {
    slot: '08:50',
    title: 'Agents et restrictions d\'outils',
    objective: 'Distinguer l\'agent auteur de l\'agent de revue.',
    points: [
      'iac-author : lecture, édition, recherche, outils MCP du registre ; aucun terminal',
      'iac-review : lecture et recherche seulement',
      'Un transfert entre agents n\'est pas une approbation de déploiement',
    ],
    notes: 'La restriction d\'outils est déclarative ; elle reste à vérifier sur la version figée de VS Code (G3).',
    transition: 'Les skills apportent la connaissance métier à ces agents.',
  },
  {
    slot: '08:50',
    title: 'Skills avm-terraform et ado-pipeline-terraform',
    objective: 'Savoir ce qu\'une skill apporte et quand elle est chargée.',
    points: [
      'avm-terraform : versions figées, contrat des composants, règles Key Vault',
      'ado-pipeline-terraform : installation vérifiée, Checkov, plan sauvegardé',
      'Chargées à la demande selon la description de la skill',
    ],
    notes: 'Ouvrir SKILL.md et le fichier de référence du contrat des composants.',
    transition: 'Pour vérifier les versions, l\'agent interroge le registre par MCP.',
  },
  {
    slot: '08:50',
    title: 'MCP : registre Terraform et bonnes pratiques',
    objective: 'Comprendre les deux serveurs MCP déclarés dans .mcp.json.',
    points: [
      'Serveur Terraform v1.4.1 limité à search_modules et get_module_details',
      'Aucun jeton HCP, opérations Terraform désactivées',
      'Azure MCP : bonnes pratiques Terraform en lecture seule',
      'Repli : README AVM balisés à la version retenue',
    ],
    code: '.mcp.json',
    notes: 'Montrer la liste des serveurs MCP dans VS Code. Le format .mcp.json est à vérifier en G3/G8.',
    transition: 'Voyons maintenant les modules AVM et une première génération.',
  },
  {
    slot: '08:50',
    title: 'AVM, versions figées et démonstration iac-author',
    objective: 'Voir l\'agent générer le stockage et corriger une erreur.',
    points: [
      'Stockage 0.11.0, Key Vault 0.13.2, Log Analytics 0.7.0',
      'Aucune version « latest », aucune branche principale, aucun init -upgrade',
      'Démonstration : génération du stockage, erreur relevée et corrigée',
    ],
    notes: 'Démonstration de 20 minutes. Provoquer une erreur réaliste, par exemple un nom d\'entrée absent du README, et la faire corriger en citant la source.',
    transition: 'À vous : générez le socle complet.',
  },
  {
    slot: '09:30',
    title: 'Lab I1 : générer le socle',
    objective: 'Générer ADLS, Key Vault, Log Analytics et diagnostics avec iac-author.',
    points: [
      'Invite /i1-generer-socle avec besoin.md',
      'Versions citées avec leur source',
      'Relecture du diff avant acceptation',
      'Verrou multiplateforme régénéré et vérifié',
    ],
    notes: 'Durée 75 minutes. Point de contrôle à 10:30 : lab/solution/i1/terraform.',
    transition: 'La preuve de fin de lab tient en quatre commandes.',
  },
  {
    slot: '09:30',
    title: 'Preuves locales : fmt, validate et Checkov',
    objective: 'Obtenir des contrôles déterministes verts avant la demande de tirage.',
    points: [
      'Leur réussite ne prouve pas la sécurité du déploiement',
      'Un échec ne prouve pas une faille Azure',
    ],
    code: 'terraform fmt -check -recursive\nterraform init -backend=false -input=false -lockfile=readonly\nterraform validate\ncheckov -d . --framework terraform --config-file ../.checkov.yaml',
    notes: 'Faire lire les commandes à voix haute. Elles figurent en entier dans le guide du lab I1.',
    transition: 'Après la pause, le pipeline exécutera ces mêmes contrôles.',
  },
  {
    slot: '11:00',
    title: 'Lab I2 : générer le pipeline',
    objective: 'Générer le YAML avec la skill ado-pipeline-terraform.',
    points: [
      'Validate sans identifiant Azure, Plan sauvegardé avec manifeste',
      'Apply limité à main, hors demande de tirage',
      'Réglages hors YAML : approbateurs, délai, autorisations',
    ],
    notes: 'Durée 60 minutes. Point de contrôle : lab/solution/i2/pipelines.',
    transition: 'Le plan de ce lab sert à apprendre ; il ne sera jamais appliqué.',
  },
  {
    slot: '11:00',
    title: 'Plan pédagogique et contrôle négatif',
    objective: 'Prouver qu\'un contrôle déterministe bloque un changement non conforme.',
    points: [
      'Exécution de la demande de tirage : Validate et Plan, Apply ignorée',
      'Indentation fautive poussée : échec de terraform fmt',
      'Manifeste lu, rendu du plan jamais copié dans Copilot',
    ],
    notes: 'Faire constater que l\'étape Plan ne démarre pas quand Validate échoue.',
    transition: 'Après le dîner, voyons qui a le droit d\'appliquer.',
  },
  {
    slot: '13:00',
    title: 'Fédération d\'identité de charge de travail',
    objective: 'Expliquer l\'authentification du pipeline sans secret.',
    points: [
      'Connexion de service fédérée : aucun secret stocké',
      'Identités plan et apply distinctes par binôme',
      'Accès ARM, accès au backend et autorisation Azure DevOps : trois frontières',
    ],
    flow: ['Pipeline', 'Jeton OIDC Azure DevOps', 'Entra ID', 'Identité du binôme', 'Groupe du binôme'],
    diagramDescription: 'Le pipeline obtient un jeton OIDC d\'Azure DevOps, l\'échange auprès d\'Entra ID contre un jeton de l\'identité du binôme, puis agit sur le seul groupe de ressources du binôme.',
    notes: 'Contrat de fédération à valider en répétition (G4/G11).',
    transition: 'Une identité ne suffit pas : il faut aussi une approbation humaine.',
  },
  {
    slot: '13:00',
    title: 'Approbation croisée et sensibilité des plans',
    objective: 'Comprendre pourquoi le binôme pair approuve et ce que contient un plan.',
    points: [
      'Approbateurs : le binôme pair ; auto-approbation interdite',
      'Plan appliqué exactement : commit, empreinte, verrou, âge de 60 minutes au plus',
      'Plans et états sensibles : jamais dans Git, Pages ni Copilot',
      'Un hash seul n\'est pas une signature de provenance',
    ],
    notes: 'Le délai de 60 minutes est une règle pédagogique. État changé ou plan expiré : nouveau plan, nouvelle approbation.',
    transition: 'Deux autres garde-fous complètent le dispositif.',
  },
  {
    slot: '13:00',
    title: 'Azure Policy en Audit et Checkov',
    objective: 'Situer la conformité continue par rapport à l\'analyse statique.',
    points: [
      'Checkov : analyse du code avant le plan',
      'Azure Policy en mode Audit : constat après déploiement, sans blocage',
      'Aucune politique Deny pendant l\'atelier',
    ],
    notes: 'La conformité Policy sera consultée au lab I4.',
    transition: 'À vous d\'appliquer un plan approuvé.',
  },
  {
    slot: '13:20',
    title: 'Lab I3 : nouveau plan, approbation et application',
    objective: 'Appliquer le plan approuvé et prouver l\'absence de dérive.',
    points: [
      'Fusion dans main : nouveau plan',
      'Approbation par le binôme pair, application de ce même plan',
      'Vérification ARM et Log Analytics',
      'Plan sans changement',
    ],
    notes: 'Durée 55 minutes. Aucun fichier de point de contrôle : l\'objectif porte sur l\'approbation.',
    transition: 'Après la pause, un agent de revue examinera une demande piégée.',
  },
  {
    slot: '14:30',
    title: 'Lab I4 : revue par iac-review',
    objective: 'Relever les défauts d\'une demande de tirage piégée.',
    points: [
      'Correctif piégé appliqué sur une branche de revue',
      'Invite /i4-revue-iac sur terraform/',
      'Preuve, risque et correction pour chaque écart',
      'Conformité Azure Policy consultée',
    ],
    notes: 'Durée 30 minutes. Révéler la liste des défauts injectés à 14:50.',
    transition: 'L\'agent a relevé les défauts ; que se passe-t-il si on lui demande d\'appliquer ?',
  },
  {
    slot: '14:30',
    title: 'Limites des agents et refus d\'exécution',
    objective: 'Distinguer une consigne d\'une barrière technique.',
    points: [
      'L\'agent refuse d\'appliquer : consigne et restriction d\'outils',
      'Les vraies barrières : politique de branche, plan sauvegardé, approbation',
      'Un agent peut manquer un défaut : la revue humaine reste requise',
    ],
    notes: 'Ne jamais présenter le refus de l\'agent comme un contrôle d\'accès.',
    transition: 'Voyons le même processus appliqué à Fabric et Azure ML.',
  },
  {
    slot: '15:00',
    title: 'Démonstration Fabric F2 et Azure ML',
    objective: 'Montrer une capacité Fabric et un workspace Azure ML déployés par Terraform.',
    points: [
      'azurerm_fabric_capacity, SKU F2, administrée par un groupe animateur',
      'Workspace Azure ML par AVM 0.10.0, stockage non HNS dédié',
      'Pause de la capacité en fin de démonstration',
    ],
    notes: 'Durée 40 minutes, réduite à 20 minutes Fabric seul en cas de retard. Prix F2 de liste américain, prix canadien à confirmer.',
    transition: 'Ce socle prépare directement l\'atelier données.',
  },
  {
    slot: '15:00',
    title: 'Lien vers l\'atelier données et les cas santé',
    objective: 'Relier le socle du jour aux cas d\'usage de l\'atelier 2.',
    points: [
      'Workspace de l\'atelier 2 créé à J-14 par le même code, jamais détruit aujourd\'hui',
      'Médaillon, dépersonnalisation et ML classique sur données synthétiques',
      'Même règle : Copilot propose, une personne décide',
    ],
    notes: 'Distinguer clairement le workspace de démonstration du workspace de l\'atelier 2.',
    transition: 'Il reste à prouver que l\'on sait tout détruire proprement.',
  },
  {
    slot: '15:40',
    title: 'Lab I5 : destruction approuvée et inventaire',
    objective: 'Détruire le socle par un plan de destruction approuvé.',
    points: [
      'Pipeline manuel : plan -destroy sauvegardé et inventaire',
      'Approbation du binôme pair',
      'État vide, groupe vide, Key Vault en suppression réversible',
    ],
    notes: 'Durée 30 minutes. La purge des coffres et le backend d\'état relèvent de l\'organisateur.',
    transition: 'Que faut-il de plus pour passer en production ?',
  },
  {
    slot: '16:10',
    title: 'Feuille de route production',
    objective: 'Lister les écarts entre la tranche du jour et une plateforme de production.',
    points: [
      'Réseau privé, points de terminaison privés, passerelles',
      'Entrepôt, Power BI, gestion des secrets',
      'Politiques Deny, surveillance et exploitation',
      'Gel des versions et répétition avant chaque mise à jour',
    ],
    notes: 'Ne rien promettre sur les délais. Relier chaque élément à une décision de l\'organisation de santé.',
    transition: 'Terminons par votre propre cas.',
  },
  {
    slot: '16:10',
    title: 'Fiche « mon cas », quiz et rétroaction',
    objective: 'Ancrer l\'apprentissage dans un cas réel et mesurer la progression.',
    points: [
      'Fiche « mon cas » : 10 minutes, sans donnée réelle',
      'Quiz post-atelier',
      'Rétroaction sur la journée',
    ],
    notes: 'Rappeler qu\'aucun objectif sauté n\'est déclaré validé. Distribuer les liens d\'évaluation.',
    transition: 'Fin de la journée.',
  },
];

if (slides.length !== EXPECTED_SLIDES) {
  throw new Error(`Le deck doit compter ${EXPECTED_SLIDES} diapositives, pas ${slides.length}.`);
}
const titles = new Set(slides.map((slide) => slide.title));
if (titles.size !== slides.length) {
  throw new Error('Chaque diapositive doit avoir un titre unique.');
}

const number = (index) => String(index + 1).padStart(2, '0');

function buildDeck() {
  const pptx = new PptxGenJS();
  pptx.layout = 'LAYOUT_WIDE';
  pptx.author = GENERIC_NAME;
  pptx.company = GENERIC_NAME;
  pptx.title = 'Atelier GitHub Copilot pour l\'infrastructure Azure';
  pptx.subject = 'IaC Terraform AVM et pipeline Azure DevOps générés avec GitHub Copilot';
  pptx.theme = { headFontFace: FONT, bodyFontFace: FONT, lang: LANG };

  pptx.defineSlideMaster({
    title: 'CONTENU',
    background: { color: C.white },
    objects: [
      { rect: { x: 0, y: 0, w: '100%', h: 0.15, fill: { color: C.blue } } },
      {
        text: {
          text: 'Atelier GitHub Copilot : infrastructure Azure',
          options: { x: 0.5, y: 7.0, w: 8, h: 0.3, fontFace: FONT, fontSize: 11, color: C.textSec, lang: LANG },
        },
      },
      {
        placeholder: {
          options: {
            name: 'title', type: 'title', x: 0.5, y: 0.35, w: 12.3, h: 0.9,
            fontFace: FONT, fontSize: 32, bold: true, color: C.blueDark, valign: 'middle', lang: LANG,
          },
          text: '',
        },
      },
    ],
    slideNumber: { x: 12.2, y: 7.0, w: 0.8, h: 0.3, fontFace: FONT, fontSize: 11, color: C.textSec },
  });

  slides.forEach((slide, index) => {
    const s = pptx.addSlide({ masterName: 'CONTENU' });
    s.addText(slide.title, { placeholder: 'title' });

    s.addText(`${slide.slot} · ${slide.objective}`, {
      x: 0.5, y: 1.25, w: 12.3, h: 0.5,
      fontFace: FONT, fontSize: 18, italic: true, color: C.textSec, lang: LANG,
    });

    const hasSide = Boolean(slide.flow);
    const hasCode = Boolean(slide.code);
    const bodyWidth = hasSide ? 6.0 : 12.3;
    const bodyHeight = hasCode ? 2.6 : 4.8;

    s.addText(
      slide.points.map((point) => ({ text: point, options: { bullet: true } })),
      {
        x: 0.5, y: 1.95, w: bodyWidth, h: bodyHeight,
        fontFace: FONT, fontSize: 22, color: C.text, valign: 'top', paraSpaceAfter: 10, lang: LANG,
      },
    );

    if (hasCode) {
      s.addText(slide.code, {
        x: 0.5, y: 4.7, w: 12.3, h: 2.0,
        fontFace: MONO, fontSize: 16, color: C.text, valign: 'top',
        fill: { color: C.codeBg }, line: { color: C.border, width: 0.75 }, margin: 0.15,
      });
    }

    if (hasSide) {
      const boxHeight = 0.62;
      const gap = 0.28;
      slide.flow.forEach((label, step) => {
        const y = 1.95 + step * (boxHeight + gap);
        s.addText(label, {
          shape: pptx.shapes.ROUNDED_RECTANGLE,
          x: 7.4, y, w: 5.2, h: boxHeight, rectRadius: 0.1,
          fill: { color: C.card }, line: { color: C.border, width: 1 },
          fontFace: FONT, fontSize: 16, color: C.blueDark, align: 'center', valign: 'middle', lang: LANG,
        });
        if (step < slide.flow.length - 1) {
          s.addShape(pptx.shapes.LINE, {
            x: 10.0, y: y + boxHeight, w: 0, h: gap,
            line: { color: C.blue, width: 1.5, endArrowType: 'triangle' },
          });
        }
      });
      s.addText(`Description du schéma : ${slide.diagramDescription}`, {
        x: 0.5, y: 6.25, w: 12.3, h: 0.6,
        fontFace: FONT, fontSize: 13, color: C.textSec, lang: LANG,
      });
    }

    s.addNotes(`${slide.notes}\n\nTransition : ${slide.transition}`);
  });

  return pptx;
}

function mermaidFlow(labels) {
  const lines = ['```mermaid', 'flowchart LR'];
  labels.forEach((label, index) => {
    const node = `n${index}["${label}"]`;
    lines.push(index === 0 ? `    ${node}` : `    n${index - 1} --> ${node}`);
  });
  lines.push('```');
  return lines.join('\n');
}

function buildStoryboard() {
  const out = [
    '---',
    'title: Storyboard du deck infrastructure',
    'description: Équivalent HTML des 24 diapositives du deck de l\'atelier infrastructure, avec objectifs, notes et transitions',
    'ms.date: 2026-12-03',
    'ms.topic: reference',
    'keywords:',
    '  - storyboard',
    '  - diapositives',
    '  - animation',
    'estimated_reading_time: 12',
    '---',
    '',
    '<!-- Fichier généré par scripts/deck/build-deck.mjs : modifier la structure de données du script, puis régénérer. -->',
    '',
    '## Utilisation',
    '',
    'Ce storyboard est l\'équivalent accessible du deck [atelier-infra-fr.pptx](../assets/supports/atelier-infra-fr.pptx). Il compte 24 diapositives réparties dans les créneaux de théorie, de démonstration et d\'introduction des labs ; les diapositives n\'ajoutent aucun temps à l\'[agenda](../agenda.md). Les commandes complètes figurent dans les [guides de labs](../labs/index.md).',
    '',
    '| Créneau | Diapositives |',
    '|---------|--------------|',
  ];

  const bySlot = new Map();
  slides.forEach((slide, index) => {
    if (!bySlot.has(slide.slot)) bySlot.set(slide.slot, []);
    bySlot.get(slide.slot).push(number(index));
  });
  for (const [slot, numbers] of bySlot) {
    const range = numbers.length === 1 ? numbers[0] : `${numbers[0]}-${numbers[numbers.length - 1]}`;
    out.push(`| ${slot.padEnd(7)} | ${range.padEnd(12)} |`);
  }
  out.push('');

  let currentSlot = '';
  slides.forEach((slide, index) => {
    if (slide.slot !== currentSlot) {
      currentSlot = slide.slot;
      out.push(`## Créneau ${slide.slot}`, '');
    }
    out.push(`### Diapositive ${number(index)} : ${slide.title}`, '');
    out.push(`* Objectif : ${slide.objective}`);
    out.push('* Contenu :');
    slide.points.forEach((point) => out.push(`    * ${point}`));
    out.push('');
    if (slide.code) {
      out.push('```text', slide.code, '```', '');
    }
    if (slide.flow) {
      out.push(mermaidFlow(slide.flow), '');
      out.push(`Description du schéma : ${slide.diagramDescription}`, '');
    }
    out.push(`Notes : ${slide.notes}`, '');
    out.push(`Transition : ${slide.transition}`, '');
  });

  return `${out.join('\n').trimEnd()}\n`;
}

const pptx = buildDeck();
await mkdir(path.dirname(deckPath), { recursive: true });
await pptx.writeFile({ fileName: deckPath });

await mkdir(path.dirname(storyboardPath), { recursive: true });
await writeFile(storyboardPath, buildStoryboard(), 'utf8');

console.log(`Deck : ${path.relative(repoRoot, deckPath)} (${slides.length} diapositives)`);
console.log(`Storyboard : ${path.relative(repoRoot, storyboardPath)}`);
