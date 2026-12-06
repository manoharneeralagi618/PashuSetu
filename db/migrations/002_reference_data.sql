-- Diseases and symptoms used for screening.
-- Kannada and Hindi names to be checked by a native speaker and a veterinarian.

insert into diseases (code, name_en, name_kn, name_hi, notifiable) values
  ('fmd',         'Foot-and-Mouth Disease',       'ಕಾಲುಬಾಯಿ ರೋಗ',          'खुरपका-मुंहपका रोग',     true),
  ('lsd',         'Lumpy Skin Disease',           'ಚರ್ಮಗಂಟು ರೋಗ',          'लम्पी त्वचा रोग',        true),
  ('hs',          'Haemorrhagic Septicaemia',     'ಗಳಲೆ ರೋಗ',              'गलघोंटू',                true),
  ('bq',          'Black Quarter',                'ಚಪ್ಪೆ ರೋಗ',              'लंगड़ी बुखार',            true),
  ('brucellosis', 'Brucellosis',                  'ಬ್ರುಸೆಲ್ಲೋಸಿಸ್',          'ब्रुसेलोसिस',             true),
  ('anthrax',     'Anthrax',                      'ಆಂಥ್ರಾಕ್ಸ್',              'एंथ्रेक्स',                true),
  ('theileriosis','Theileriosis',                 'ಥೈಲೇರಿಯೋಸಿಸ್',           'थाइलेरियोसिस',           false),
  ('mastitis',    'Mastitis',                     'ಕೆಚ್ಚಲು ಬಾವು',           'थनैला रोग',              false),
  ('bloat',       'Bloat',                        'ಹೊಟ್ಟೆ ಉಬ್ಬರ',           'अफारा',                  false),
  ('ppr',         'Peste des Petits Ruminants',   'ಪಿಪಿಆರ್',                'पीपीआर (बकरी प्लेग)',     true),
  ('other',       'Other / Not determined',       'ಇತರೆ',                  'अन्य',                   false);

insert into symptoms (code, name_en, name_kn, name_hi, category, is_red_flag, sort_order) values
  ('high_fever',      'High fever (above 103°F)',          'ತೀವ್ರ ಜ್ವರ (103°F ಮೇಲೆ)',            'तेज़ बुखार (103°F से अधिक)',       'red_flag',    true,  1),
  ('salivation',      'Excessive salivation / drooling',   'ಬಾಯಲ್ಲಿ ಜೊಲ್ಲು ಸುರಿಯುವುದು',          'अत्यधिक लार गिरना',               'red_flag',    true,  2),
  ('mouth_blisters',  'Blisters on mouth or tongue',       'ಬಾಯಲ್ಲಿ ಮತ್ತು ನಾಲಿಗೆಯಲ್ಲಿ ಗುಳ್ಳೆಗಳು',  'मुंह या जीभ पर छाले',             'red_flag',    true,  3),
  ('lameness',        'Limping / lameness',                'ಕುಂಟುವುದು / ಕಾಲು ನೋವು',             'लंगड़ाना',                        'red_flag',    true,  4),
  ('hoof_lesions',    'Wounds or blisters between hooves', 'ಗೊರಸುಗಳ ನಡುವೆ ಗಾಯ ಅಥವಾ ಗುಳ್ಳೆ',      'खुरों के बीच घाव या छाले',          'red_flag',    true,  5),
  ('skin_nodules',    'Skin nodules / lumps',              'ಚರ್ಮದಲ್ಲಿ ಗಂಟುಗಳು',                 'त्वचा पर गांठें',                  'red_flag',    true,  6),
  ('throat_swelling', 'Swelling of throat or neck',        'ಗಂಟಲು ಅಥವಾ ಕುತ್ತಿಗೆ ಊತ',            'गले या गर्दन में सूजन',             'red_flag',    true,  7),
  ('breathing',       'Difficulty breathing',              'ಉಸಿರಾಟದ ತೊಂದರೆ',                  'सांस लेने में कठिनाई',             'red_flag',    true,  8),
  ('sudden_death',    'Sudden death in herd',              'ಹಿಂಡಿನಲ್ಲಿ ಹಠಾತ್ ಸಾವು',              'झुंड में अचानक मौत',              'red_flag',    true,  9),
  ('bleeding',        'Bleeding from nose, mouth or anus', 'ಮೂಗು, ಬಾಯಿ ಅಥವಾ ಗುದದಿಂದ ರಕ್ತಸ್ರಾವ',    'नाक, मुंह या गुदा से खून आना',      'red_flag',    true,  10),
  ('off_feed',        'Off feed / loss of appetite',       'ಮೇವು ತಿನ್ನದಿರುವುದು',                'चारा न खाना',                     'appetite',    false, 20),
  ('milk_drop',       'Sudden drop in milk yield',         'ಹಾಲು ತೀವ್ರ ಕಡಿಮೆಯಾಗುವುದು',          'दूध में अचानक कमी',               'appetite',    false, 21),
  ('bloating',        'Bloating / swollen belly',          'ಹೊಟ್ಟೆ ಉಬ್ಬರ / ಊತ',                 'पेट फूलना',                       'appetite',    false, 22),
  ('diarrhoea',       'Diarrhoea',                         'ಭೇದಿ',                            'दस्त',                           'appetite',    false, 23),
  ('udder_swelling',  'Swollen or hard udder',             'ಕೆಚ್ಚಲು ಊತ ಅಥವಾ ಗಟ್ಟಿಯಾಗುವುದು',       'थन में सूजन या सख्ती',             'appetite',    false, 24),
  ('abnormal_milk',   'Clots or blood in milk',            'ಹಾಲಿನಲ್ಲಿ ಗಡ್ಡೆ ಅಥವಾ ರಕ್ತ',            'दूध में थक्के या खून',             'appetite',    false, 25),
  ('nasal_discharge', 'Nasal discharge / watery eyes',     'ಮೂಗು-ಕಣ್ಣಿನಲ್ಲಿ ನೀರು',               'नाक बहना / आंखों से पानी',          'general',     false, 30),
  ('lethargy',        'Dull / weak / lying down a lot',    'ಮಂಕಾಗಿರುವುದು / ನಿತ್ರಾಣ',             'सुस्ती / कमजोरी',                  'general',     false, 31),
  ('swollen_lymph',   'Swollen lymph nodes',               'ದುಗ್ಧರಸ ಗ್ರಂಥಿ ಊತ',                 'लसीका ग्रंथियों में सूजन',           'general',     false, 32),
  ('leg_swelling',    'Hot painful swelling on leg',       'ಕಾಲಿನಲ್ಲಿ ಬಿಸಿ ನೋವಿನ ಊತ',            'पैर में गर्म दर्दनाक सूजन',          'general',     false, 33),
  ('abortion',        'Abortion / weak calf',              'ಗರ್ಭಪಾತ / ದುರ್ಬಲ ಕರು',               'गर्भपात / कमजोर बछड़ा',             'general',     false, 34);
