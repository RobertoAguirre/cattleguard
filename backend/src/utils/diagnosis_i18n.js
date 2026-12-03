/**
 * Bilingual diagnosis copy for CattleGuard scan results, written in plain language for ranchers.
 * Keys match Roboflow class labels (cattle-diseases / cow-diseases / wound models / CattleGuard NWS labels).
 * symptoms = "what we saw", recommendation = "what to do".
 */

function pickLang(lang) {
  if (lang == null || lang === '') return 'en';
  const raw = String(lang).toLowerCase();
  return raw.startsWith('es') ? 'es' : 'en';
}

const REPORT_ES = 'Si confirmas gusanos (larvas), aparta al animal y avisa a tu veterinario y a SENASICA.';
const REPORT_EN = 'If you confirm maggots (larvae), separate the animal and notify your veterinarian and the state veterinarian or USDA APHIS.';

const BRD = {
  es: {
    label: 'Posible enfermedad respiratoria (BRD)',
    symptoms: 'Señales compatibles con problema respiratorio: tos, moco, respiración rápida, orejas caídas o poco apetito.',
    recommendation: 'Aparta al animal y llama a tu veterinario. Mientras antes se trate, mejor.'
  },
  en: {
    label: 'Possible respiratory disease (BRD)',
    symptoms: 'Signs compatible with a breathing problem: cough, nasal discharge, fast breathing, drooping ears or low appetite.',
    recommendation: 'Separate the animal and call your veterinarian. Early treatment works best.'
  }
};

const DIAGNOSIS_INFO = {
  lumpy: {
    es: {
      label: 'Posible dermatosis nodular (bultos en la piel)',
      symptoms: 'Se ven bultos o nódulos en la piel. Puede venir con fiebre, moco y poco apetito.',
      recommendation: 'Aparta al animal del resto y llama a tu veterinario. Es una enfermedad que se debe reportar.'
    },
    en: {
      label: 'Possible lumpy skin disease (skin nodules)',
      symptoms: 'Lumps or nodules are visible on the skin. May come with fever, nasal discharge and low appetite.',
      recommendation: 'Separate the animal and call your veterinarian. This disease must be reported.'
    }
  },
  skin: {
    es: {
      label: 'Posible problema de piel',
      symptoms: 'La piel se ve enrojecida, con costras, escamas o sin pelo en algunas zonas.',
      recommendation: 'Revisa la zona de cerca. Puede ser por parásitos, hongos o roces; tu veterinario puede indicar el tratamiento.'
    },
    en: {
      label: 'Possible skin problem',
      symptoms: 'Skin looks red, crusty, scaly or has hairless patches.',
      recommendation: 'Check the area closely. It may be parasites, fungus or rubbing; your veterinarian can recommend treatment.'
    }
  },
  dermatitis: {
    es: {
      label: 'Posible irritación de piel (dermatitis)',
      symptoms: 'Piel inflamada o roja, con comezón, costras o caída de pelo.',
      recommendation: 'Busca la causa (humedad, parásitos, contacto con algo irritante) y consulta a tu veterinario.'
    },
    en: {
      label: 'Possible skin irritation (dermatitis)',
      symptoms: 'Inflamed or red skin, itching, scabs or hair loss.',
      recommendation: 'Look for the cause (moisture, parasites, irritant contact) and consult your veterinarian.'
    }
  },
  disease: {
    es: {
      label: 'Posibles señales de enfermedad',
      symptoms: 'El animal se ve diferente a lo normal: decaído o con el pelaje en mal estado.',
      recommendation: 'Obsérvalo unos días (si come, si se mueve, si respira bien) y consulta a tu veterinario si no mejora.'
    },
    en: {
      label: 'Possible signs of illness',
      symptoms: 'The animal looks different from normal: dull or with a poor coat.',
      recommendation: 'Watch it for a few days (eating, moving, breathing) and consult your veterinarian if it does not improve.'
    }
  },
  contagious: {
    es: {
      label: 'Posible enfermedad contagiosa',
      symptoms: 'Lo que se ve podría ser una enfermedad que se pasa a otros animales.',
      recommendation: 'Aparta al animal por precaución y pide revisión a tu veterinario.'
    },
    en: {
      label: 'Possible contagious disease',
      symptoms: 'What we see could be a disease that spreads to other animals.',
      recommendation: 'Separate the animal as a precaution and ask your veterinarian to check it.'
    }
  },
  ecthym: {
    es: {
      label: 'Posible ectima (costras en boca o patas)',
      symptoms: 'Costras en boca, hocico o patas. Es un virus más común en borregos, pero puede afectar al ganado.',
      recommendation: 'Evita que tenga contacto con otros animales y consulta a tu veterinario. Usa guantes al revisarlo.'
    },
    en: {
      label: 'Possible orf (crusts on mouth or feet)',
      symptoms: 'Crusts on the mouth, muzzle or feet. A virus more common in sheep that can affect cattle.',
      recommendation: 'Keep it away from other animals and consult your veterinarian. Wear gloves when handling.'
    }
  },
  respiratory: BRD,
  brd: BRD,
  '(brd)': BRD,
  bovine: {
    es: {
      label: 'Algo fuera de lo normal',
      symptoms: 'La IA notó algo distinto en el animal, pero no puede decir qué es.',
      recommendation: 'Revisa al animal en persona o toma más fotos de cerca.'
    },
    en: {
      label: 'Something unusual',
      symptoms: 'The AI noticed something different on the animal but cannot tell what it is.',
      recommendation: 'Check the animal in person or take more close-up photos.'
    }
  },
  unlabeled: {
    es: {
      label: 'Hallazgo sin identificar',
      symptoms: 'La IA notó algo distinto, pero no sabe a qué corresponde.',
      recommendation: 'Revisa al animal en persona o pide opinión a tu veterinario.'
    },
    en: {
      label: 'Unidentified finding',
      symptoms: 'The AI noticed something different but cannot classify it.',
      recommendation: 'Check the animal in person or ask your veterinarian.'
    }
  },
  'pressure-wound': {
    es: {
      label: 'Posible herida o raspón en la piel',
      symptoms: 'La IA marcó una zona de piel que parece lastimada o raspada.',
      recommendation: `Revisa la zona marcada. Si la piel está abierta, límpiala y protégela: cualquier herida abierta atrae a la mosca del gusano barrenador. ${REPORT_ES}`
    },
    en: {
      label: 'Possible wound or scrape',
      symptoms: 'The AI marked an area of skin that looks injured or scraped.',
      recommendation: `Check the marked area. If the skin is open, clean and protect it: any open wound attracts the screwworm fly. ${REPORT_EN}`
    }
  },
  'wound-ulser': {
    es: {
      label: 'Posible llaga o herida abierta',
      symptoms: 'La IA marcó una zona que parece una llaga o herida abierta, con posible líquido o costra.',
      recommendation: `Busca gusanos (larvas blancas), mal olor o líquido saliendo de la herida. Límpiala y aplica el tratamiento contra moscas que indique tu veterinario. ${REPORT_ES}`
    },
    en: {
      label: 'Possible open sore or wound',
      symptoms: 'The AI marked an area that looks like an open sore or wound, possibly with fluid or a scab.',
      recommendation: `Look for maggots (white larvae), bad smell or fluid coming from the wound. Clean it and apply the fly treatment your veterinarian recommends. ${REPORT_EN}`
    }
  },
  'orthopaedic-wounds': {
    es: {
      label: 'Posible lesión en patas',
      symptoms: 'La IA marcó una zona que podría ser un golpe, inflamación o herida en patas o pezuñas.',
      recommendation: 'Revisa si cojea o le duele. Limpia cualquier herida y consulta a tu veterinario si no apoya bien la pata.'
    },
    en: {
      label: 'Possible leg injury',
      symptoms: 'The AI marked an area that could be a bump, swelling or wound on the legs or hooves.',
      recommendation: 'Check for limping or pain. Clean any wound and consult your veterinarian if it does not bear weight.'
    }
  },
  wound: {
    es: {
      label: 'Posible herida',
      symptoms: 'La IA marcó una zona que parece un corte o abertura en la piel.',
      recommendation: `Limpia y desinfecta la herida y vigílala. Las heridas abiertas atraen a la mosca del gusano barrenador. ${REPORT_ES}`
    },
    en: {
      label: 'Possible wound',
      symptoms: 'The AI marked an area that looks like a cut or break in the skin.',
      recommendation: `Clean, disinfect and watch the wound. Open wounds attract the screwworm fly. ${REPORT_EN}`
    }
  },
  cut: {
    es: {
      label: 'Posible corte',
      symptoms: 'Parece una herida por algo filoso, con bordes marcados y posible sangrado.',
      recommendation: 'Detén el sangrado, limpia y desinfecta. Si es profunda, tu veterinario puede necesitar suturarla.'
    },
    en: {
      label: 'Possible cut',
      symptoms: 'Looks like a wound from something sharp, with clear edges and possible bleeding.',
      recommendation: 'Stop the bleeding, clean and disinfect. If deep, your veterinarian may need to stitch it.'
    }
  },
  burn: {
    es: {
      label: 'Posible quemadura',
      symptoms: 'Piel roja, con ampollas o tejido dañado por calor o algún químico.',
      recommendation: 'Enfría la zona con agua, no revientes las ampollas y consulta a tu veterinario.'
    },
    en: {
      label: 'Possible burn',
      symptoms: 'Red skin, blisters or tissue damaged by heat or a chemical.',
      recommendation: 'Cool the area with water, do not pop blisters and consult your veterinarian.'
    }
  },
  scratch: {
    es: {
      label: 'Posible rasguño',
      symptoms: 'Lesión superficial en la piel, un poco roja.',
      recommendation: 'Límpialo y desinféctalo para evitar infección y que lleguen moscas.'
    },
    en: {
      label: 'Possible scratch',
      symptoms: 'Shallow skin injury, slightly red.',
      recommendation: 'Clean and disinfect it to prevent infection and flies.'
    }
  },
  // Clases del modelo propio CattleGuard NWS
  fresh_wound: {
    es: {
      label: 'Herida abierta reciente',
      symptoms: 'Se ve una herida abierta y fresca. Es justo donde la mosca del gusano barrenador pone sus huevos.',
      recommendation: 'Limpia la herida hoy y aplica un tratamiento contra moscas indicado por tu veterinario. Revísala cada 2 o 3 días.'
    },
    en: {
      label: 'Fresh open wound',
      symptoms: 'A fresh open wound is visible. This is exactly where the screwworm fly lays its eggs.',
      recommendation: 'Clean the wound today and apply a fly treatment recommended by your veterinarian. Check it every 2–3 days.'
    }
  },
  myiasis_suspect: {
    es: {
      label: 'Posible gusano barrenador',
      symptoms: 'La herida tiene señales de infestación: crece, supura líquido o tiene huecos.',
      recommendation: `Revisa la herida hoy mismo y busca larvas. ${REPORT_ES}`
    },
    en: {
      label: 'Possible screwworm infestation',
      symptoms: 'The wound shows signs of infestation: growing, oozing fluid or with pockets.',
      recommendation: `Inspect the wound today and look for larvae. ${REPORT_EN}`
    }
  },
  larvae_visible: {
    es: {
      label: 'Larvas visibles en la herida',
      symptoms: 'Se ven gusanos (larvas) dentro de la herida.',
      recommendation: 'Aparta al animal de inmediato, no muevas ganado del rancho y avisa hoy a tu veterinario y a SENASICA. Guarda muestras de las larvas si te lo piden.'
    },
    en: {
      label: 'Larvae visible in the wound',
      symptoms: 'Maggots (larvae) are visible inside the wound.',
      recommendation: 'Separate the animal immediately, do not move cattle off the ranch and notify your veterinarian and the state veterinarian or USDA APHIS today. Keep larvae samples if requested.'
    }
  },
  lumpy_skin: {
    es: {
      label: 'Posible dermatosis nodular (bultos en la piel)',
      symptoms: 'Se ven bultos o nódulos en la piel.',
      recommendation: 'Aparta al animal y llama a tu veterinario. Es una enfermedad que se debe reportar.'
    },
    en: {
      label: 'Possible lumpy skin disease (skin nodules)',
      symptoms: 'Lumps or nodules are visible on the skin.',
      recommendation: 'Separate the animal and call your veterinarian. This disease must be reported.'
    }
  }
};

export function getDiagnosisInfo(classKey, lang = 'en') {
  const L = pickLang(lang);
  const key = (classKey || '').toLowerCase().trim();
  const entry = DIAGNOSIS_INFO[key];
  if (entry) return entry[L];
  return L === 'en'
    ? {
        label: classKey || 'Finding',
        symptoms: 'The AI noticed something in this area.',
        recommendation: 'Check the animal in person or ask your veterinarian.'
      }
    : {
        label: classKey || 'Hallazgo',
        symptoms: 'La IA notó algo en esta zona.',
        recommendation: 'Revisa al animal en persona o pide opinión a tu veterinario.'
      };
}

/** Nivel de certeza en palabras: high ≥ 80%, medium ≥ 60%, low < 60% */
export function certaintyLevel(confidence) {
  if (confidence >= 0.8) return 'high';
  if (confidence >= 0.6) return 'medium';
  return 'low';
}

/**
 * Titular y pasos concretos para el ganadero según el resultado.
 * @returns {{ headline: string, actions: string[] }}
 */
export function buildActionPlan({ classification, hasWounds, hasDiseases, qualityIssues = [], lang = 'en' }) {
  const en = pickLang(lang) === 'en';
  let plan;

  if (classification === 'critical') {
    plan = en
      ? {
          headline: 'Attend to this animal today',
          actions: [
            'Separate the animal from the herd.',
            'Call your veterinarian and show them this photo.',
            'Check the marked area closely: look for maggots, bad smell or fluid.',
            REPORT_EN
          ]
        }
      : {
          headline: 'Atiende a este animal hoy',
          actions: [
            'Aparta al animal del resto del hato.',
            'Llama a tu veterinario y muéstrale esta foto.',
            'Revisa de cerca la zona marcada: busca gusanos, mal olor o líquido.',
            REPORT_ES
          ]
        };
  } else if (classification === 'suspicious' && hasWounds) {
    plan = en
      ? {
          headline: 'Check this animal up close',
          actions: [
            'Look at the area marked on the photo.',
            'Look for maggots (white larvae), bad smell or fluid in the wound.',
            'If there is an open wound, clean it and apply a fly treatment recommended by your veterinarian.',
            'Take another photo in 2–3 days to see if it improves.'
          ]
        }
      : {
          headline: 'Revisa a este animal de cerca',
          actions: [
            'Revisa la zona marcada en la foto.',
            'Busca gusanos (larvas blancas), mal olor o líquido en la herida.',
            'Si hay herida abierta, límpiala y aplica un tratamiento contra moscas indicado por tu veterinario.',
            'Vuelve a tomarle foto en 2 o 3 días para ver si mejora.'
          ]
        };
  } else if (classification === 'suspicious' && hasDiseases) {
    plan = en
      ? {
          headline: 'Possible health problem',
          actions: [
            'Watch whether the animal eats, moves and breathes normally.',
            'Check the skin closely where the finding is.',
            'Call your veterinarian if you notice fever, lumps or weakness.'
          ]
        }
      : {
          headline: 'Posible problema de salud',
          actions: [
            'Observa si el animal come, se mueve y respira normal.',
            'Revisa la piel de cerca en la zona del hallazgo.',
            'Llama a tu veterinario si notas fiebre, bultos o decaimiento.'
          ]
        };
  } else {
    plan = en
      ? {
          headline: 'No signs of a problem',
          actions: [
            'Keep checking the herd as usual.',
            'During fly season, check calves’ navels and recent wounds (castration, dehorning, ear tags).'
          ]
        }
      : {
          headline: 'No se ven señales de problema',
          actions: [
            'Sigue revisando al hato con normalidad.',
            'En temporada de mosca, revisa ombligos de becerros y heridas recientes (castración, descorne, aretes).'
          ]
        };
  }

  const badPhoto = qualityIssues.some(i => i !== 'no_cattle');
  if (badPhoto) {
    plan.actions.unshift(en
      ? 'Take another sharper, closer photo with good light to confirm this result.'
      : 'Toma otra foto más nítida, cercana y con buena luz para confirmar este resultado.');
  }
  return plan;
}

export function buildDiagnosticoGeneral({
  classification,
  combinedConfidence,
  wounds,
  sortedDiseases,
  isHealthy,
  lang = 'en'
}) {
  const L = pickLang(lang);
  const precision = Math.round(combinedConfidence * 100);
  const woundLabels = wounds.slice(0, 3).map(w => getDiagnosisInfo(w.class, L).label);
  const diseaseLabels = sortedDiseases.slice(0, 3).map(d => getDiagnosisInfo(d.name, L).label);

  if (isHealthy && wounds.length === 0) {
    return L === 'en'
      ? `No disease signs or wounds were detected (model confidence ${precision}%). This result is indicative and does not replace a veterinarian.`
      : `No se detectaron signos de enfermedad ni heridas (confianza del modelo ${precision}%). Este resultado es orientativo y no sustituye a un veterinario.`;
  }

  const parts = [];
  if (wounds.length > 0) {
    parts.push(
      L === 'en'
        ? `${wounds.length} possible wound(s): ${woundLabels.join(', ')}.`
        : `${wounds.length} posible(s) herida(s): ${woundLabels.join(', ')}.`
    );
  }
  if (sortedDiseases.length > 0) {
    parts.push(
      L === 'en'
        ? `Possible signs of: ${diseaseLabels.join(', ')}.`
        : `Posibles signos de: ${diseaseLabels.join(', ')}.`
    );
  }

  return L === 'en'
    ? `Model confidence ${precision}%. ${parts.join(' ')} This result is indicative and does not replace a veterinarian.`
    : `Confianza del modelo ${precision}%. ${parts.join(' ')} Este resultado es orientativo y no sustituye a un veterinario.`;
}

export function buildSummaryCopy({
  classification,
  isHealthy,
  hasWounds,
  hasDiseases,
  wounds,
  sortedDiseases,
  lang = 'en'
}) {
  const L = pickLang(lang);
  const statusLabels =
    L === 'en'
      ? { healthy: 'Healthy', suspicious: 'Suspicious', critical: 'Critical' }
      : { healthy: 'Sano', suspicious: 'Sospechoso', critical: 'Crítico' };
  const statusLabel = statusLabels[classification] || classification;
  const woundLabel = wounds[0] ? getDiagnosisInfo(wounds[0].class, L).label : '';
  const diseaseLabel = sortedDiseases[0] ? getDiagnosisInfo(sortedDiseases[0].name, L).label : '';

  let message = '';
  if (isHealthy && !hasWounds) {
    message = L === 'en'
      ? 'No wounds or disease signs were found in this photo.'
      : 'No se encontraron heridas ni señales de enfermedad en esta foto.';
  } else if (hasWounds && !hasDiseases) {
    message = wounds.length === 1
      ? (L === 'en' ? `We found: ${woundLabel}.` : `Encontramos: ${woundLabel}.`)
      : (L === 'en'
          ? `We found ${wounds.length} areas that look like wounds.`
          : `Encontramos ${wounds.length} zonas que parecen heridas.`);
  } else if (hasDiseases && !hasWounds) {
    message = sortedDiseases.length === 1
      ? (L === 'en' ? `We found: ${diseaseLabel}.` : `Encontramos: ${diseaseLabel}.`)
      : (L === 'en'
          ? `We found ${sortedDiseases.length} possible health signs.`
          : `Encontramos ${sortedDiseases.length} posibles señales de salud.`);
  } else {
    message = L === 'en'
      ? `We found ${wounds.length} possible wound(s) and ${sortedDiseases.length} possible health sign(s).`
      : `Encontramos ${wounds.length} posible(s) herida(s) y ${sortedDiseases.length} posible(s) señal(es) de salud.`;
  }

  const healthyDiagnosis =
    L === 'en'
      ? {
          diagnosisLabel: 'No signs detected',
          symptoms: 'No wounds or disease signs were found in this photo.',
          recommendation: 'Keep checking the herd as usual.',
          noFindingsLabel: 'No findings'
        }
      : {
          diagnosisLabel: 'Sin señales detectadas',
          symptoms: 'No se encontraron heridas ni señales de enfermedad en esta foto.',
          recommendation: 'Sigue revisando al hato con normalidad.',
          noFindingsLabel: 'Sin hallazgos'
        };

  return { statusLabel, message, healthyDiagnosis };
}

export { pickLang };
