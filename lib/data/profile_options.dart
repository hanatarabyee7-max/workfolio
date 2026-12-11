// University directory: Egyptian State Information Service (17 July 2026)
// https://sis.gov.eg/en/egyptians-abroad-portal/education/university-education/updated-list-of-accredited-higher-education-institutions/
// and Supreme Council of Universities: https://scu.eg/
// Major choices are a cross-institution subject taxonomy, not a claim that
// every university offers every major. An exact unlisted major can be entered.
const egyptGovernorates = <String>[
  'Alexandria',
  'Aswan',
  'Asyut',
  'Beheira',
  'Beni Suef',
  'Cairo',
  'Dakahlia',
  'Damietta',
  'Faiyum',
  'Gharbia',
  'Giza',
  'Ismailia',
  'Kafr El Sheikh',
  'Luxor',
  'Matrouh',
  'Minya',
  'Monufia',
  'New Valley',
  'North Sinai',
  'Port Said',
  'Qalyubia',
  'Qena',
  'Red Sea',
  'Sharqia',
  'Sohag',
  'South Sinai',
  'Suez',
];

final egyptUniversities = <String>[
  ..._lines('''
Cairo University
Alexandria University
Ain Shams University
Assiut University
Tanta University
Mansoura University
Zagazig University
Capital University (formerly Helwan University)
Minia University
Menoufia University
Suez Canal University
Qena University (formerly South Valley University)
Benha University
Fayoum University
Beni Suef University
Kafrelsheikh University
Sohag University
Port Said University
Damanhour University
Aswan University
Damietta University
Sadat City University
Suez University
Arish University
New Valley University
Matrouh University
Luxor University
Hurghada University
Al-Azhar University
6th October University
October University for Modern Sciences and Arts (MSA)
Misr University for Science and Technology (MUST)
Misr International University (MIU)
German University in Cairo (GUC)
Al-Ahram Canadian University
British University in Egypt (BUE)
Modern University for Technology and Information (MTI)
Sinai University
Pharos University in Alexandria
Nahda University in Beni Suef
Future University in Egypt (FUE)
Egyptian Russian University
Delta University for Science and Technology
Heliopolis University
New Giza University (NGU)
Deraya University
Badr University in Cairo
Horus University
Egyptian Chinese University
Merit University
Sphinx University
Peace University (El Salam University)
Badr University in Assiut
New Salhia University
Al Hayah University
May University in Cairo
El Riada University for Science and Technology
Innovation University
City University of Cairo
Rasheed University
Badya University
Wadi El Nile University in Fayoum
Lotus University in Minya
Obour University for Modern Sciences and Technology
Memphis University
East Capital University
Egyptian University in El Alamein
New Egypt University
King Salman International University
Alamein International University
Galala University
New Mansoura University
Egyptian E-Learning National University
Nile University
French University in Egypt (UFE)
Egypt University of Informatics (EUI)
Helwan National University
Mansoura National University
Benha National University
Menoufia National University
Beni Suef National University
Assiut National University
South Valley National University
Minia National University
East Port Said National University
Alexandria National University
Zagazig National University
New Ismailia National University
Suez National University
Damanhour National University
Cairo National University
Ain Shams National University
Sohag National University
Kafr El Sheikh National University
New Valley National University
Fayoum National University
Tanta National University
Luxor National University
Damietta National University
Sadat City National University
International University of Science, Arts and Technology
Zewail City of Science and Technology
Egypt-Japan University of Science and Technology (E-JUST)
American University in Cairo (AUC)
German International University (GIU)
ESLSCA University Egypt
Technische Universität Berlin – El Gouna
Senghor University
Arab Academy for Science, Technology and Maritime Transport (AASTMT)
Arab Open University (AOU)
Arab Academy for Banking and Financial Sciences
Institute of Arab Research and Studies
University of Prince Edward Island – Cairo
Coventry University – Cairo
NOVA University Lisbon – Cairo
University of Hertfordshire – Egypt
University of London – Cairo
University of Lancashire – Cairo
University of East London – Cairo
Kazan Federal University – Cairo
Saint Petersburg State University – Cairo
Anglia Ruskin University – Egypt
Delta Technological University
New Cairo Technological University
Beni Suef Technological University
Borg El Arab Technological University
Samannoud Technological University
6th October Technological University
New Assiut Technological University
New Thebes Technological University
East Port Said Technological University
Fayoum International Technological University
Assiut International Technological University
Egypt International Technological University
Elsewedy University of Technology
Saxony Egypt University for Applied Sciences and Technology
Academy of Arts
Military Technical College
Egyptian Military Academy
Police Academy
'''),
]..sort();

final academicMajors = _lines('''
Accounting
Actuarial Science
Advertising
Agricultural Economics
Agricultural Engineering
Agriculture
Agronomy
Anatomy
Animal Production
Animation
Anthropology
Applied Arts
Applied Mathematics
Arabic Language and Literature
Archaeology
Architecture
Art Education
Artificial Intelligence
Astronomy
Audiology
Automotive Engineering
Banking and Finance
Biochemistry
Bioinformatics
Biology
Biomedical Engineering
Biomedical Sciences
Biophysics
Biotechnology
Botany
Business Administration
Business Analytics
Business Information Systems
Ceramics
Chemical Engineering
Chemistry
Civil Engineering
Clinical Pharmacy
Clinical Psychology
Cloud Computing
Commerce
Communication and Electronics Engineering
Communication Design
Computer Engineering
Computer Science
Computer and Information Sciences
Construction Engineering
Conservation and Restoration
Costume Design
Cybersecurity
Dairy Science
Data Science
Dentistry
Digital Business
Digital Marketing
Digital Media
Economics
Education
Educational Psychology
Electrical Engineering
Electromechanical Engineering
Electronics Engineering
Embedded Systems
Energy Engineering
English Language and Literature
Entrepreneurship
Environmental Engineering
Environmental Science
Fashion Design
Film and Television
Fine Arts
Finance
Fisheries and Aquaculture
Food Science and Technology
Forestry
French Language and Literature
Game Design
Genetics
Geography
Geology
Geophysics
German Language and Literature
Graphic Design
Health Informatics
Health Sciences
History
Hospitality Management
Human Medicine
Human Resource Management
Illustration
Industrial Design
Industrial Engineering
Information Systems
Information Technology
Interior Architecture
Interior Design
International Business
International Relations
Islamic Studies
Italian Language and Literature
Japanese Language
Journalism
Landscape Architecture
Law
Library and Information Science
Linguistics
Logistics and Supply Chain Management
Machine Learning
Marine Engineering
Marine Science
Marketing
Mass Communication
Materials Science and Engineering
Mathematics
Mechanical Engineering
Mechatronics Engineering
Medical Laboratory Sciences
Medical Imaging
Medicine
Microbiology
Mineral Resources Engineering
Mining Engineering
Molecular Biology
Multimedia Design
Music Education
Nanotechnology
Network Engineering
New Media
Nursing
Nutrition and Dietetics
Occupational Therapy
Oceanography
Optometry
Painting
Petroleum Engineering
Pharmaceutical Sciences
Pharmacy
Philosophy
Photography
Physical Education
Physical Therapy
Physics
Political Science
Power Engineering
Primary Education
Printmaking
Product Design
Production Engineering
Prosthetics and Orthotics
Psychology
Public Administration
Public Health
Public Relations
Radiology
Renewable Energy Engineering
Robotics
Scenography
Sculpture
Social Work
Sociology
Software Engineering
Soil Science
Spanish Language and Literature
Special Education
Speech and Language Therapy
Sports Science
Statistics
Structural Engineering
Surveying and GIS
Telecommunications Engineering
Textile Design
Textile Engineering
Theater
Tourism and Hotels
Translation and Interpretation
Transportation Engineering
Urban Planning
User Experience Design
Veterinary Medicine
Visual Communication
Web Development
Zoology
Chinese Language and Literature
Russian Language and Literature
Korean Language and Literature
Hebrew Language and Literature
Persian Language and Literature
Turkish Language and Literature
Comparative Literature
Early Childhood Education
Specific Education
Industrial Technology
Railway Technology
Information and Communication Technology
''')..sort();

final professionalSkills = _lines('''
3D Modeling
3D Animation
Accounting
Adobe After Effects
Adobe Illustrator
Adobe InDesign
Adobe Photoshop
Adobe Premiere Pro
Advertising
Agile
AI Engineering
Android Development
Animation
Arabic
Architecture
Artificial Intelligence
AutoCAD
Brand Identity
Brand Strategy
Business Analysis
Business Development
C
C#
C++
CAD
Cloud Computing
Communication
Content Creation
Content Strategy
Content Writing
Copywriting
Customer Service
Cybersecurity
Data Analysis
Data Engineering
Data Science
Data Visualization
Database Management
Digital Marketing
Django
E-commerce
Editing
Email Marketing
English
Event Planning
Excel
Figma
Financial Analysis
Flutter
Front-end Development
Full-stack Development
Game Development
Google Analytics
Google Ads
Graphic Design
HTML
CSS
Human Resources
Illustration
Interior Design
iOS Development
Java
JavaScript
Kotlin
Leadership
Logo Design
Machine Learning
Market Research
Marketing
Motion Graphics
Networking
Node.js
Photography
PHP
Power BI
Presentation Design
Product Design
Product Management
Project Management
Proofreading
Prototyping
Public Relations
Python
React
Recruiting
Research
Sales
Search Engine Optimization (SEO)
Social Media Management
Software Engineering
SQL
Storytelling
Swift
Teaching
Teamwork
Technical Writing
Time Management
Translation
TypeScript
UI Design
UX Design
UX Research
Video Editing
Video Production
Visual Design
Web Design
Web Development
WordPress
Blender
Cinema 4D
Unity
Unreal Engine
Design Systems
Wireframing
Usability Testing
Accessibility
DevOps
Docker
Kubernetes
AWS
Azure
Git
REST APIs
Quality Assurance
Testing
Information Security
Supply Chain Management
Operations Management
Financial Modeling
Bookkeeping
''')..sort();

const professionalWebsites = [
  'LinkedIn',
  'Behance',
  'Dribbble',
  'GitHub',
  'GitLab',
  'Personal website',
  'Instagram',
  'Facebook',
  'YouTube',
  'X / Twitter',
  'TikTok',
  'Medium',
  'ArtStation',
  'Vimeo',
  'Notion',
  'Pinterest',
  'Stack Overflow',
  'ResearchGate',
  'Google Scholar',
  'Upwork',
  'Fiverr',
  'Other website',
];

List<String> _lines(String source) => source
    .trim()
    .split('\n')
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

final phoneCountries = _lines('''
Egypt|20
Afghanistan|93
Albania|355
Algeria|213
Andorra|376
Angola|244
Anguilla|1-264
Antigua and Barbuda|1-268
Argentina|54
Armenia|374
Aruba|297
Australia|61
Austria|43
Azerbaijan|994
Bahamas|1-242
Bahrain|973
Bangladesh|880
Barbados|1-246
Belarus|375
Belgium|32
Belize|501
Benin|229
Bermuda|1-441
Bhutan|975
Bolivia|591
Bosnia and Herzegovina|387
Botswana|267
Brazil|55
British Virgin Islands|1-284
Brunei|673
Bulgaria|359
Burkina Faso|226
Burundi|257
Cambodia|855
Cameroon|237
Canada|1
Cape Verde|238
Cayman Islands|1-345
Central African Republic|236
Chad|235
Chile|56
China|86
Colombia|57
Comoros|269
Congo|242
DR Congo|243
Cook Islands|682
Costa Rica|506
Croatia|385
Cuba|53
Curaçao|599
Cyprus|357
Czechia|420
Denmark|45
Djibouti|253
Dominica|1-767
Dominican Republic|1-809
Ecuador|593
El Salvador|503
Equatorial Guinea|240
Eritrea|291
Estonia|372
Eswatini|268
Ethiopia|251
Fiji|679
Finland|358
France|33
French Guiana|594
French Polynesia|689
Gabon|241
Gambia|220
Georgia|995
Germany|49
Ghana|233
Gibraltar|350
Greece|30
Greenland|299
Grenada|1-473
Guadeloupe|590
Guam|1-671
Guatemala|502
Guinea|224
Guinea-Bissau|245
Guyana|592
Haiti|509
Honduras|504
Hong Kong|852
Hungary|36
Iceland|354
India|91
Indonesia|62
Iran|98
Iraq|964
Ireland|353
Israel|972
Italy|39
Ivory Coast|225
Jamaica|1-876
Japan|81
Jordan|962
Kazakhstan|7
Kenya|254
Kiribati|686
Kosovo|383
Kuwait|965
Kyrgyzstan|996
Laos|856
Latvia|371
Lebanon|961
Lesotho|266
Liberia|231
Libya|218
Liechtenstein|423
Lithuania|370
Luxembourg|352
Macau|853
Madagascar|261
Malawi|265
Malaysia|60
Maldives|960
Mali|223
Malta|356
Marshall Islands|692
Martinique|596
Mauritania|222
Mauritius|230
Mayotte|262
Mexico|52
Micronesia|691
Moldova|373
Monaco|377
Mongolia|976
Montenegro|382
Montserrat|1-664
Morocco|212
Mozambique|258
Myanmar|95
Namibia|264
Nauru|674
Nepal|977
Netherlands|31
New Caledonia|687
New Zealand|64
Nicaragua|505
Niger|227
Nigeria|234
North Korea|850
North Macedonia|389
Northern Mariana Islands|1-670
Norway|47
Oman|968
Pakistan|92
Palau|680
Palestine|970
Panama|507
Papua New Guinea|675
Paraguay|595
Peru|51
Philippines|63
Poland|48
Portugal|351
Puerto Rico|1-787
Qatar|974
Réunion|262
Romania|40
Russia|7
Rwanda|250
Saint Kitts and Nevis|1-869
Saint Lucia|1-758
Saint Vincent and the Grenadines|1-784
Samoa|685
San Marino|378
São Tomé and Príncipe|239
Saudi Arabia|966
Senegal|221
Serbia|381
Seychelles|248
Sierra Leone|232
Singapore|65
Sint Maarten|1-721
Slovakia|421
Slovenia|386
Solomon Islands|677
Somalia|252
South Africa|27
South Korea|82
South Sudan|211
Spain|34
Sri Lanka|94
Sudan|249
Suriname|597
Sweden|46
Switzerland|41
Syria|963
Taiwan|886
Tajikistan|992
Tanzania|255
Thailand|66
Timor-Leste|670
Togo|228
Tonga|676
Trinidad and Tobago|1-868
Tunisia|216
Türkiye|90
Turkmenistan|993
Turks and Caicos Islands|1-649
Tuvalu|688
Uganda|256
Ukraine|380
United Arab Emirates|971
United Kingdom|44
United States|1
Uruguay|598
Uzbekistan|998
Vanuatu|678
Vatican City|39
Venezuela|58
Vietnam|84
Virgin Islands (US)|1-340
Yemen|967
Zambia|260
Zimbabwe|263
Wallis and Futuna|681
Tokelau|690
Saint Pierre and Miquelon|508
Saint Helena|290
Norfolk Island|672
Niue|683
Jersey|44
Isle of Man|44
Guernsey|44
Falkland Islands|500
Faroe Islands|298
Åland Islands|358
American Samoa|1-684
''');
String callingCode(String country) =>
    '+${country.split('|').last.replaceAll('-', '')}';
String phoneCountryLabel(String country) =>
    '${country.split('|').first} (${callingCode(country)})';

// Most national dialling trunk prefixes are not part of the international
// number. Italy and Vatican City retain their leading zero.
String nationalPhoneNumber(String country, String digits) {
  final name = country.split('|').first;
  if (['Italy', 'Vatican City'].contains(name)) return digits.trim();
  return digits.trim().replaceFirst(RegExp(r'^0'), '');
}
