from datetime import datetime, time, timedelta

from django.core.management.base import BaseCommand
from django.db import transaction
from django.utils import timezone

from apps.church.models import (
    ChurchInfo,
    ChurchInfoTranslation,
    CoreBelief,
    CoreBeliefTranslation,
    DailyDevotional,
    DailyDevotionalTranslation,
    Event,
    EventTranslation,
    Sermon,
    SermonNoteTemplate,
    SermonNoteTemplateTranslation,
    SermonTranslation,
)

# 16 Fundamental Truths (Assemblies of God / Lighthouse Fellowship Napoli) in EN, IT, FR, ES
FUNDAMENTAL_TRUTHS: tuple[dict[str, object], ...] = (
    {
        'order': 1,
        'refs': '2 Timothy 3:15-17; 1 Thessalonians 2:13; 2 Peter 1:21',
        'translations': {
            'en': (
                'The Scriptures Inspired',
                'The Scriptures, both the Old and New Testaments, are verbally inspired of God and are the infallible, authoritative rule of faith and conduct.',
            ),
            'it': (
                'Le Scritture Ispirate',
                'Le Scritture, sia l’Antico che il Nuovo Testamento, sono ispirate da Dio e costituiscono la regola infallibile e autorevole di fede e condotta.',
            ),
            'fr': (
                'Les Écritures Inspirées',
                'Les Écritures, Ancien et Nouveau Testaments, sont inspirées de Dieu et constituent la règle infaillible et souveraine de foi et de conduite.',
            ),
            'es': (
                'La Inspiración de las Escrituras',
                'Las Escrituras, tanto el Antiguo como el Nuevo Testamento, son verbalmente inspiradas por Dios y constituyen la regla infalible de fe y conducta.',
            ),
        },
    },
    {
        'order': 2,
        'refs': 'Deuteronomy 6:4; Isaiah 43:10-11; Matthew 28:19; Luke 3:22',
        'translations': {
            'en': (
                'The One True God',
                'The one true God has revealed Himself as the eternally self-existent "I AM," the Creator of heaven and earth, existing in three persons: Father, Son, and Holy Spirit.',
            ),
            'it': (
                'L’Unico Vero Dio',
                'L’unico vero Dio si è rivelato come l’eterno "IO SONO", Creatore del cielo e della terra, esistente in tre persone: Padre, Figlio e Spirito Santo.',
            ),
            'fr': (
                'Le Seul Vrai Dieu',
                'Le seul vrai Dieu s’est révélé comme l’éternel « JE SUIS », Créateur du ciel et de la terre, existant en trois personnes : Père, Fils et Saint-Esprit.',
            ),
            'es': (
                'El Único Dios Verdadero',
                'El único Dios verdadero se ha revelado como el eterno «YO SOY», Creador del cielo y de la tierra, existiendo en tres personas: Padre, Hijo y Espíritu Santo.',
            ),
        },
    },
    {
        'order': 3,
        'refs': 'Matthew 1:23; Hebrews 7:26; 1 Corinthians 15:3-4; Acts 1:9-11',
        'translations': {
            'en': (
                'The Deity of the Lord Jesus Christ',
                'The Lord Jesus Christ is the eternal Son of God, born of a virgin, lived a sinless life, performed miracles, died for our sins, rose bodily, and is exalted at God’s right hand.',
            ),
            'it': (
                'La Divinità del Signore Gesù Cristo',
                'Il Signore Gesù Cristo è l’eterno Figlio di Dio, nato da una vergine, vissuto senza peccato, morto per i nostri peccati, risorto e innalzato alla destra di Dio.',
            ),
            'fr': (
                'La Divinité du Seigneur Jésus-Christ',
                'Le Seigneur Jésus-Christ est le Fils éternel de Dieu, né d’une vierge, sans péché, mort pour nos péchés, ressuscité et élevé à la droite de Dieu.',
            ),
            'es': (
                'La Deidad del Señor Jesucristo',
                'El Señor Jesucristo es el Hijo eterno de Dios, nacido de una virgen, vivió sin pecado, murió por nuestros pecados, resucitó y está exaltado a la diestra de Dios.',
            ),
        },
    },
    {
        'order': 4,
        'refs': 'Genesis 1:26-27; Genesis 3:6; Romans 5:12-19',
        'translations': {
            'en': (
                'The Fall of Man',
                'Man was created good and upright, yet by voluntary transgression fell and thereby incurred both physical and spiritual death, which is separation from God.',
            ),
            'it': (
                'La Caduta dell’Uomo',
                'L’uomo fu creato buono e retto, ma per trasgressione volontaria cadde, incorrendo nella morte fisica e spirituale, cioè la separazione da Dio.',
            ),
            'fr': (
                'La Chute de l’Homme',
                'L’homme a été créé bon et droit, mais par transgression volontaire il est tombé, entraînant la mort physique et spirituelle, qui est la séparation d’avec Dieu.',
            ),
            'es': (
                'La Caída del Hombre',
                'El hombre fue creado bueno y justo, pero por transgresión voluntaria cayó, incurriendo en la muerte física y espiritual, que es la separación de Dios.',
            ),
        },
    },
    {
        'order': 5,
        'refs': 'Luke 24:47; John 3:3; Romans 10:13-15; Ephesians 2:8',
        'translations': {
            'en': (
                'The Salvation of Man',
                'Man’s only hope of redemption is through the shed blood of Jesus Christ, received through repentance toward God and faith toward the Lord Jesus Christ.',
            ),
            'it': (
                'La Salvezza dell’Uomo',
                'L’unica speranza di redenzione per l’uomo è attraverso il sangue sparso di Gesù Cristo, ricevuta mediante il ravvedimento verso Dio e la fede in Gesù Cristo.',
            ),
            'fr': (
                'Le Salut de l’Homme',
                'Le seul espoir de rédemption pour l’homme réside dans le sang versé de Jésus-Christ, reçu par la repentance envers Dieu et la foi en Jésus-Christ.',
            ),
            'es': (
                'La Salvación del Hombre',
                'La única esperanza de redención para el hombre es mediante la sangre derramada de Jesucristo, recibida por el arrepentimiento ante Dios y la fe en Cristo.',
            ),
        },
    },
    {
        'order': 6,
        'refs': 'Matthew 28:19; Romans 6:4; 1 Corinthians 11:26',
        'translations': {
            'en': (
                'The Ordinances of the Church',
                'We practice water baptism by immersion for all who repent and believe in Christ, and Holy Communion as a memorial of His suffering, death, and promised return.',
            ),
            'it': (
                'Le Ordinanze della Chiesa',
                'Pratichiamo il battesimo in acqua per immersione per tutti i credenti e la Santa Cena come memoriale della sofferenza, morte e promesso ritorno di Cristo.',
            ),
            'fr': (
                'Les Ordonnances de l’Église',
                'Nous pratiquons le baptême d’eau par immersion pour les croyants ainsi que la Sainte Cène en mémoire de la souffrance, de la mort et du retour promis de Christ.',
            ),
            'es': (
                'Las Ordenanzas de la Iglesia',
                'Practicamos el bautismo en agua por inmersión para quienes creen en Cristo y la Santa Cena en memoria de Su sufrimiento, muerte y prometido regreso.',
            ),
        },
    },
    {
        'order': 7,
        'refs': 'Luke 24:49; Acts 1:4-8; Acts 2:4; 1 Corinthians 12:1-31',
        'translations': {
            'en': (
                'The Baptism in the Holy Spirit',
                'All believers are entitled to and should ardently seek the promise of the Father, the baptism in the Holy Spirit, which endues them with power for life and service.',
            ),
            'it': (
                'Il Battesimo nello Spirito Santo',
                'Tutti i credenti hanno diritto e dovrebbero cercare ardentemente la promessa del Padre, il battesimo nello Spirito Santo, che dona potenza per la vita e il servizio.',
            ),
            'fr': (
                'Le Baptême dans le Saint-Esprit',
                'Tous les croyants peuvent et doivent rechercher ardemment la promesse du Père, le baptême dans le Saint-Esprit, qui revêt de puissance pour la vie et le service.',
            ),
            'es': (
                'El Bautismo en el Espíritu Santo',
                'Todos los creyentes tienen derecho y deben buscar ardientemente la promesa del Padre, el bautismo en el Espíritu Santo, que otorga poder para la vida y el servicio.',
            ),
        },
    },
    {
        'order': 8,
        'refs': 'Acts 2:4; Acts 10:44-46; Acts 19:6',
        'translations': {
            'en': (
                'The Initial Physical Evidence of the Baptism in the Holy Spirit',
                'The baptism of believers in the Holy Spirit is witnessed by the initial physical sign of speaking with other tongues as the Spirit of God gives utterance.',
            ),
            'it': (
                'L’Evidenza Fisica Iniziale del Battesimo nello Spirito Santo',
                'Il battesimo dei credenti nello Spirito Santo è testimoniato dal segno fisico iniziale del parlare in altre lingue come lo Spirito di Dio dà di esprimersi.',
            ),
            'fr': (
                'Le Signe Physique Initial du Baptême dans le Saint-Esprit',
                'Le baptême des croyants dans le Saint-Esprit est attesté par le signe physique initial de parler en d’autres langues selon que l’Esprit donne de s’exprimer.',
            ),
            'es': (
                'La Evidencia Física Inicial del Bautismo en el Espíritu Santo',
                'El bautismo de los creyentes en el Espíritu Santo se evidencia con la señal física inicial de hablar en otras lenguas según el Espíritu les dé que hablen.',
            ),
        },
    },
    {
        'order': 9,
        'refs': 'Romans 12:1-2; 1 Thessalonians 5:23; Hebrews 12:14',
        'translations': {
            'en': (
                'Sanctification',
                'Sanctification is an act of separation from that which is evil and of dedication unto God, realized daily through the power of the Holy Spirit.',
            ),
            'it': (
                'La Santificazione',
                'La santificazione è un atto di separazione dal male e di dedicazione a Dio, vissuto ogni giorno nella potenza dello Spirito Santo.',
            ),
            'fr': (
                'La Sanctification',
                'La sanctification est un acte de séparation du mal et de consécration à Dieu, vécu chaque jour par la puissance du Saint-Esprit.',
            ),
            'es': (
                'La Santificación',
                'La santificación es un acto de separación de todo lo malo y de dedicación a Dios, realizado diariamente mediante el poder del Espíritu Santo.',
            ),
        },
    },
    {
        'order': 10,
        'refs': 'Ephesians 1:22-23; Matthew 28:19-20; 1 Corinthians 12:13',
        'translations': {
            'en': (
                'The Church and Its Mission',
                'The Church is the Body of Christ, called to evangelize the world, worship God, build up believers into maturity, and demonstrate God’s love and compassion.',
            ),
            'it': (
                'La Chiesa e la Sua Missione',
                'La Chiesa è il Corpo di Cristo, chiamata a evangelizzare il mondo, adorare Dio, edificare i credenti e dimostrare l’amore e la compassione di Dio.',
            ),
            'fr': (
                'L’Église et sa Mission',
                'L’Église est le Corps de Christ, appelée à évangéliser le monde, adorer Dieu, édifier les croyants et manifester l’amour et la compassion de Dieu.',
            ),
            'es': (
                'La Iglesia y su Misión',
                'La Iglesia es el Cuerpo de Cristo, llamada a evangelizar el mundo, adorar a Dios, edificar a los creyentes y demostrar el amor y la compasión de Dios.',
            ),
        },
    },
    {
        'order': 11,
        'refs': 'Mark 16:15-20; John 4:23-24; Ephesians 4:11-16',
        'translations': {
            'en': (
                'The Ministry',
                'A divinely called and scripturally ordained ministry has been provided by our Lord to lead the Church in evangelism, worship, discipleship, and service.',
            ),
            'it': (
                'Il Ministero',
                'Un ministero chiamato da Dio e ordinato secondo le Scritture è stato provveduto dal Signore per guidare la Chiesa nell’evangelizzazione, adorazione e servizio.',
            ),
            'fr': (
                'Le Ministère',
                'Un ministère divinement appelé et ordonné selon les Écritures a été donné par le Seigneur pour conduire l’Église dans l’évangélisation, la louange et le service.',
            ),
            'es': (
                'El Ministerio',
                'Nuestro Señor ha provisto un ministerio divinamente llamado y bíblicamente ordenado para guiar a la Iglesia en la evangelización, adoración y servicio.',
            ),
        },
    },
    {
        'order': 12,
        'refs': 'Isaiah 53:4-5; Matthew 8:16-17; James 5:14-16',
        'translations': {
            'en': (
                'Divine Healing',
                'Divine healing is an integral part of the gospel; deliverance from sickness is provided for in the atonement and is the privilege of all believers.',
            ),
            'it': (
                'La Guarigione Divina',
                'La guarigione divina è parte integrante del Vangelo; la liberazione dalla malattia è provveduta nell’espiazione ed è privilegio di tutti i credenti.',
            ),
            'fr': (
                'La Guérison Divine',
                'La guérison divine fait partie intégrante de l’Évangile ; la délivrance de la maladie est pourvue dans l’expiation et constitue le privilège de tous les croyants.',
            ),
            'es': (
                'Sanidad Divina',
                'La sanidad divina es parte integral del Evangelio; la liberación de la enfermedad ha sido provista en la expiación y es privilegio de todos los creyentes.',
            ),
        },
    },
    {
        'order': 13,
        'refs': '1 Thessalonians 4:16-17; Romans 8:23; Titus 2:13',
        'translations': {
            'en': (
                'The Blessed Hope',
                'The resurrection of those who have fallen asleep in Christ and their translation together with those who are alive at the coming of the Lord is the imminent blessed hope of the Church.',
            ),
            'it': (
                'La Beata Speranza',
                'La risurrezione di coloro che sono morti in Cristo e il loro rapimento insieme ai credenti viventi al ritorno del Signore è la beata speranza della Chiesa.',
            ),
            'fr': (
                'La Bienheureuse Espérance',
                'La résurrection de ceux qui sont morts en Christ et leur enlèvement avec les croyants vivants lors du retour du Seigneur constituent la bienheureuse espérance de l’Église.',
            ),
            'es': (
                'La Esperanza Bienaventurada',
                'La resurrección de los que murieron en Cristo y su arrebatamiento junto con los que estén vivos en la venida del Señor es la esperanza bienaventurada de la Iglesia.',
            ),
        },
    },
    {
        'order': 14,
        'refs': 'Zechariah 14:5; Matthew 24:27; Revelation 20:1-6',
        'translations': {
            'en': (
                'The Millennial Reign of Christ',
                'The second coming of Christ includes the visible return of Christ with His saints to reign on the earth for one thousand years in universal peace.',
            ),
            'it': (
                'Il Regno Millenario di Cristo',
                'La seconda venuta di Cristo include il Suo ritorno visibile con i Suoi santi per regnare sulla terra per mille anni nella pace universale.',
            ),
            'fr': (
                'Le Règne Millénaire de Christ',
                'La seconde venue de Christ comprend Son retour visible avec Ses saints pour régner sur la terre pendant mille ans dans une paix universelle.',
            ),
            'es': (
                'El Reino Milenial de Cristo',
                'La segunda venida de Cristo incluye Su regreso visible con Sus santos para reinar sobre la tierra durante mil años en paz universal.',
            ),
        },
    },
    {
        'order': 15,
        'refs': 'Matthew 25:46; Mark 9:43-48; Revelation 20:11-15',
        'translations': {
            'en': (
                'The Final Judgment',
                'There will be a final judgment in which the wicked dead will be raised and judged according to their works.',
            ),
            'it': (
                'Il Giudizio Finale',
                'Vi sarà un giudizio finale nel quale i morti ingiusti saranno risuscitati e giudicati secondo le loro opere.',
            ),
            'fr': (
                'Le Jugement Final',
                'Il y aura un jugement dernier au cours duquel les morts injustes seront ressuscités et jugés selon leurs œuvres.',
            ),
            'es': (
                'El Juicio Final',
                'Habrá un juicio final en el cual los muertos impíos serán resucitados y juzgados según sus obras.',
            ),
        },
    },
    {
        'order': 16,
        'refs': '2 Peter 3:13; Revelation 21:1-4; Revelation 22:1-5',
        'translations': {
            'en': (
                'The New Heavens and the New Earth',
                'According to His promise, we look for new heavens and a new earth wherein righteousness dwells forever.',
            ),
            'it': (
                'I Nuovi Cieli e la Nuova Terra',
                'Secondo la Sua promessa, aspettiamo nuovi cieli e nuova terra nei quali abiti per sempre la giustizia.',
            ),
            'fr': (
                'Les Nouveaux Cieux et la Nouvelle Terre',
                'Selon Sa promesse, nous attendons de nouveaux cieux et une nouvelle terre où la justice habitera éternellement.',
            ),
            'es': (
                'Los Cielos Nuevos y la Tierra Nueva',
                'Según Su promesa, esperamos cielos nuevos y tierra nueva, en los cuales morará la justicia para siempre.',
            ),
        },
    },
)


def _next_weekday(base_date, target_weekday: int, at_time: time) -> datetime:
    days_ahead = (target_weekday - base_date.weekday()) % 7
    if days_ahead == 0:
        days_ahead = 7
    dt = datetime.combine(base_date + timedelta(days=days_ahead), at_time)
    return timezone.make_aware(dt, timezone.get_current_timezone())


class Command(BaseCommand):
    help = 'Seeds initial multilingual content for Lighthouse Fellowship Napoli (idempotent).'

    @transaction.atomic
    def handle(self, *args, **options) -> None:
        self._seed_church_info()
        self._seed_core_beliefs()
        self._seed_events()
        sermon = self._seed_sermons()
        self._seed_sermon_notes(sermon)
        self._seed_devotionals()
        self.stdout.write(self.style.SUCCESS('Lighthouse Fellowship Napoli seed data applied successfully.'))

    def _seed_church_info(self) -> None:
        info, _ = ChurchInfo.objects.update_or_create(
            singleton_key=1,
            defaults={
                'church_name': 'Lighthouse Fellowship Napoli',
                'pastors_name': 'Pastors Joe & Mary Benecasa',
                'address': 'Via Santa Maria a Cubito, 532, 80145 Napoli NA, Italy',
                'latitude': 40.892400,
                'longitude': 14.217900,
                'website_url': 'https://www.lighthousefellowshipnapoli.org/',
                'sunday_worship_time': '10:30 AM',
                'wednesday_bible_study_time': '6:30 PM',
            },
        )

        translations = {
            'en': {
                'tagline': 'A place to belong',
                'subtitle': 'Faith • Community • Hope',
                'about_summary': (
                    'Lighthouse Fellowship Napoli is a welcoming, Bible-centered, English-speaking '
                    'international Christian church in the heart of Naples, Italy, affiliated with '
                    'International Christian Fellowship (ICF). Whether you are living in Naples or '
                    'visiting for a season, you have a home here.'
                ),
                'mission_statement': 'Bringing the Light of the Gospel to the Napoli area through worship, discipleship, and loving community.',
                'pastors_bio': 'Pastors Joe and Mary Benecasa serve the international and local community in Naples with a heart for God’s Word, prayer, and genuine fellowship.',
                'directions_note': 'Located in Chiaiano (Via Santa Maria a Cubito, 532), easily accessible via Metro Line 1 (Chiaiano station).',
                'esl_course_info': 'We host welcoming English as a Second Language (ESL) classes to help our local neighbors learn, connect, and build friendships.',
                'giving_info': 'Thank you for partnering with the mission of Lighthouse Fellowship Napoli. Please visit our website or contact our pastoral team for giving details.',
            },
            'it': {
                'tagline': 'Un luogo a cui appartenere',
                'subtitle': 'Fede • Comunità • Speranza',
                'about_summary': (
                    'Lighthouse Fellowship Napoli è una chiesa cristiana internazionale di lingua inglese '
                    'nel cuore di Napoli, incentrata sulla Bibbia e affiliata a International Christian '
                    'Fellowship (ICF). Che tu viva a Napoli o sia di passaggio, qui sei il benvenuto.'
                ),
                'mission_statement': 'Portare la Luce del Vangelo nell’area di Napoli attraverso l’adorazione, il discepolato e la comunione.',
                'pastors_bio': 'I pastori Joe e Mary Benecasa servono la comunità internazionale e locale a Napoli con amore per la Parola di Dio e la preghiera.',
                'directions_note': 'Situata a Chiaiano (Via Santa Maria a Cubito, 532), facilmente raggiungibile con la Metro Linea 1 (stazione Chiaiano).',
                'esl_course_info': 'Organizziamo corsi di lingua inglese (ESL) aperti a tutti per imparare, incontrarsi e costruire nuove amicizie.',
                'giving_info': 'Grazie per sostenere la missione di Lighthouse Fellowship Napoli. Visita il nostro sito web o contattaci per informazioni sulle donazioni.',
            },
            'fr': {
                'tagline': 'Un lieu où vous avez votre place',
                'subtitle': 'Foi • Communauté • Espérance',
                'about_summary': (
                    'Lighthouse Fellowship Napoli est une église chrétienne internationale anglophone '
                    'et centrée sur la Bible à Naples, en Italie, affiliée à International Christian '
                    'Fellowship (ICF). Résident ou visiteur, vous êtes toujours le bienvenu.'
                ),
                'mission_statement': 'Apporter la Lumière de l’Évangile à la région de Naples par la louange, le discipolat et la communion fraternelle.',
                'pastors_bio': 'Les pasteurs Joe et Mary Benecasa servent la communauté internationale et locale de Naples avec passion pour la Parole de Dieu et la prière.',
                'directions_note': 'Située à Chiaiano (Via Santa Maria a Cubito, 532), facilement accessible par le métro Ligne 1 (station Chiaiano).',
                'esl_course_info': 'Nous proposons des cours d’anglais (ESL) conviviaux pour apprendre, se rencontrer et tisser des liens d’amitié.',
                'giving_info': 'Merci de soutenir la mission de Lighthouse Fellowship Napoli. Consultez notre site web ou contactez-nous pour les modalités de don.',
            },
            'es': {
                'tagline': 'Un lugar al cual pertenecer',
                'subtitle': 'Fe • Comunidad • Esperanza',
                'about_summary': (
                    'Lighthouse Fellowship Napoli es una iglesia cristiana internacional de habla inglesa, '
                    'centrada en la Biblia en Nápoles, Italia, afiliada a International Christian '
                    'Fellowship (ICF). Ya sea que vivas en Nápoles o estés de visita, eres bienvenido.'
                ),
                'mission_statement': 'Llevar la Luz del Evangelio al área de Nápoles mediante la adoración, el discipulado y la comunidad.',
                'pastors_bio': 'Los pastores Joe y Mary Benecasa sirven a la comunidad internacional y local de Nápoles con amor por la Palabra de Dios y la oración.',
                'directions_note': 'Ubicada en Chiaiano (Via Santa Maria a Cubito, 532), de fácil acceso mediante el Metro Línea 1 (estación Chiaiano).',
                'esl_course_info': 'Ofrecemos clases de inglés (ESL) acogedoras para aprender, conectar y formar amistades en la comunidad.',
                'giving_info': 'Gracias por apoyar la misión de Lighthouse Fellowship Napoli. Visita nuestro sitio web o contáctanos para información sobre donaciones.',
            },
        }

        for lang, fields in translations.items():
            ChurchInfoTranslation.objects.update_or_create(
                church_info=info,
                language=lang,
                defaults=fields,
            )

    def _seed_core_beliefs(self) -> None:
        for item in FUNDAMENTAL_TRUTHS:
            belief, _ = CoreBelief.objects.update_or_create(
                order=item['order'],
                defaults={
                    'scripture_references': item['refs'],
                    'is_published': True,
                },
            )
            translations: dict[str, tuple[str, str]] = item['translations']  # type: ignore[assignment]
            for lang, (title, summary) in translations.items():
                CoreBeliefTranslation.objects.update_or_create(
                    belief=belief,
                    language=lang,
                    defaults={'title': title, 'summary': summary},
                )

    def _seed_events(self) -> None:
        if Event.objects.exists():
            return

        today = timezone.localdate()
        sunday_start = _next_weekday(today, 6, time(10, 30))
        wednesday_start = _next_weekday(today, 2, time(18, 30))
        thursday_start = _next_weekday(today, 3, time(19, 0))
        friday_start = _next_weekday(today, 4, time(19, 0))

        events_data = (
            (
                {
                    'category': Event.Category.SERVICE,
                    'starts_at': sunday_start,
                    'ends_at': sunday_start + timedelta(hours=1, minutes=30),
                    'is_recurring': True,
                    'is_featured': True,
                },
                {
                    'en': ('Sunday Worship Service', 'Join us for uplifting worship and teaching from God’s Word.', 'Every Sunday at 10:30 AM we gather as an international church family in Naples for Christ-centered worship, prayer, and biblical preaching.', 'Every Sunday • 10:30 AM'),
                    'it': ('Culto Domenicale', 'Unisciti a noi per un tempo di adorazione e predicazione della Parola.', 'Ogni domenica alle 10:30 ci riuniamo come famiglia internazionale a Napoli per adorare Dio, pregare e ascoltare la Parola.', 'Ogni Domenica • 10:30'),
                    'fr': ('Culte du Dimanche', 'Rejoignez-nous pour un temps de louange et d’enseignement biblique.', 'Chaque dimanche à 10h30, nous nous rassemblons à Naples pour adorer Dieu, prier et étudier Sa Parole.', 'Chaque Dimanche • 10h30'),
                    'es': ('Culto Dominical', 'Acompáñanos para un tiempo de adoración y enseñanza bíblica.', 'Cada domingo a las 10:30 AM nos reunimos como familia internacional en Nápoles para adorar, orar y escuchar la Palabra.', 'Cada Domingo • 10:30 AM'),
                },
            ),
            (
                {
                    'category': Event.Category.STUDY,
                    'starts_at': wednesday_start,
                    'ends_at': wednesday_start + timedelta(hours=1, minutes=30),
                    'is_recurring': True,
                    'is_featured': True,
                },
                {
                    'en': ('Wednesday Bible Study', 'Dive deeper into Scripture together in a warm, interactive setting.', 'An encouraging midweek gathering focused on verse-by-verse Bible study, discussion, and praying for one another.', 'Every Wednesday • 6:30 PM'),
                    'it': ('Studio Biblico del Mercoledì', 'Approfondiamo insieme la Scrittura in un clima accogliente.', 'Un incontro infrasettimanale dedicato allo studio della Bibbia, al dialogo e alla preghiera condivisa.', 'Ogni Mercoledì • 18:30'),
                    'fr': ('Étude Biblique du Mercredi', 'Approfondissons ensemble les Écritures dans une ambiance conviviale.', 'Un rendez-vous en milieu de semaine centré sur l’étude de la Bible, l’échange et la prière.', 'Chaque Mercredi • 18h30'),
                    'es': ('Estudio Bíblico de Miércoles', 'Profundiza en las Escrituras en un ambiente cálido y participativo.', 'Una reunión a mitad de semana enfocada en el estudio bíblico, conversación y oración juntos.', 'Cada Miércoles • 6:30 PM'),
                },
            ),
            (
                {
                    'category': Event.Category.COMMUNITY,
                    'starts_at': thursday_start,
                    'ends_at': thursday_start + timedelta(hours=1, minutes=30),
                    'is_recurring': True,
                    'is_featured': False,
                },
                {
                    'en': ('ESL English Language Course', 'Learn. Connect. Belong.', 'Practice English conversation in a friendly community environment open to local residents and newcomers of all levels.', 'Thursdays • 7:00 PM'),
                    'it': ('Corso di Inglese ESL', 'Impara. Connetti. Appartieni.', 'Pratica la conversazione in inglese in un ambiente amichevole aperto a tutti i livelli.', 'Giovedì • 19:00'),
                    'fr': ('Cours d’Anglais ESL', 'Apprendre. Partager. Appartenir.', 'Pratiquez l’anglais dans une atmosphère chaleureuse ouverte à tous les niveaux.', 'Jeudi • 19h00'),
                    'es': ('Curso de Inglés ESL', 'Aprende. Conecta. Pertenece.', 'Practica conversación en inglés en un ambiente amigable abierto a todos los niveles.', 'Jueves • 7:00 PM'),
                },
            ),
            (
                {
                    'category': Event.Category.COMMUNITY,
                    'starts_at': friday_start,
                    'ends_at': friday_start + timedelta(hours=2),
                    'is_recurring': False,
                    'is_featured': True,
                },
                {
                    'en': ('Church Community Night', 'Worship • Fellowship • Encouragement', 'A relaxed evening to share coffee, meet new friends from around the world, and encourage one another in faith.', 'Special Gathering'),
                    'it': ('Serata di Comunità', 'Adorazione • Comunione • Incoraggiamento', 'Una serata informale per condividere un caffè, conoscere nuovi amici e incoraggiarsi nella fede.', 'Incontro Speciale'),
                    'fr': ('Soirée Communautaire', 'Louange • Fraternité • Encouragement', 'Une soirée détendue pour partager un café, rencontrer de nouveaux amis et s’encourager dans la foi.', 'Rencontre Spéciale'),
                    'es': ('Noche de Comunidad', 'Adoración • Compañerismo • Ánimo', 'Una noche especial para compartir café, hacer nuevos amigos y animarnos mutuamente en la fe.', 'Reunión Especial'),
                },
            ),
        )

        for event_fields, tr_map in events_data:
            event = Event.objects.create(**event_fields)
            for lang, (title, short_desc, desc, recurrence) in tr_map.items():
                EventTranslation.objects.create(
                    event=event,
                    language=lang,
                    title=title,
                    short_description=short_desc,
                    description=desc,
                    recurrence_label=recurrence,
                )

    def _seed_sermons(self) -> Sermon:
        existing = Sermon.objects.order_by('-preached_on').first()
        if existing is not None:
            return existing

        today = timezone.localdate()
        sermon_1 = Sermon.objects.create(
            speaker_name='Pastor Joe Benecasa',
            preached_on=today - timedelta(days=3),
            scripture_reference='Hebrews 11:1-6',
            duration_minutes=32,
            is_published=True,
        )
        for lang, (title, series, summary) in {
            'en': ('Walking in Faith', 'Foundations of Faith', 'Discover how biblical faith moves us from uncertainty into steady trust and obedience to God’s promises.'),
            'it': ('Camminare nella Fede', 'Fondamenti della Fede', 'Scopri come la fede biblica ci guida dall’incertezza alla fiducia e all’obbedienza alle promesse di Dio.'),
            'fr': ('Marcher par la Foi', 'Fondements de la Foi', 'Découvrez comment la foi biblique nous conduit de l’incertitude vers une confiance ferme dans les promesses de Dieu.'),
            'es': ('Caminando por Fe', 'Fundamentos de la Fe', 'Descubre cómo la fe bíblica nos lleva de la incertidumbre a confiar y obedecer las promesas de Dios.'),
        }.items():
            SermonTranslation.objects.create(
                sermon=sermon_1,
                language=lang,
                title=title,
                series_name=series,
                summary=summary,
            )

        sermon_2 = Sermon.objects.create(
            speaker_name='Pastor Joe Benecasa',
            preached_on=today - timedelta(days=10),
            scripture_reference='John 3:16',
            duration_minutes=28,
            is_published=True,
        )
        for lang, (title, series, summary) in {
            'en': ('The Hope of the Gospel', 'Light in Naples', 'Exploring the heart of God’s love and how the Gospel brings lasting hope to our city.'),
            'it': ('La Speranza del Vangelo', 'Luce a Napoli', 'Esploriamo il cuore dell’amore di Dio e come il Vangelo porta una speranza duratura alla nostra città.'),
            'fr': ('L’Espérance de l’Évangile', 'Lumière à Naples', 'Explorons le cœur de l’amour de Dieu et la façon dont l’Évangile apporte une espérance durable à notre ville.'),
            'es': ('La Esperanza del Evangelio', 'Luz en Nápoles', 'Exploramos el corazón del amor de Dios y cómo el Evangelio trae esperanza duradera a nuestra ciudad.'),
        }.items():
            SermonTranslation.objects.create(
                sermon=sermon_2,
                language=lang,
                title=title,
                series_name=series,
                summary=summary,
            )

        return sermon_1

    def _seed_sermon_notes(self, sermon: Sermon) -> None:
        if SermonNoteTemplate.objects.exists():
            return

        template = SermonNoteTemplate.objects.create(
            sermon=sermon,
            speaker_name=sermon.speaker_name,
            service_date=sermon.preached_on,
            scripture_reference=sermon.scripture_reference,
            is_published=True,
        )

        notes_translations = {
            'en': (
                'Walking in Faith',
                'Sunday Worship Sermon Notes',
                'Faith is [trusting] when we cannot see.\n'
                'Faith requires [obedience] even in uncertainty.\n'
                'Faith looks forward to God’s [promises].\n'
                'Without faith it is impossible to [please] God.',
            ),
            'it': (
                'Camminare nella Fede',
                'Appunti della Predicazione Domenicale',
                'La fede è [fidarsi] anche quando non possiamo vedere.\n'
                'La fede richiede [obbedienza] anche nell’incertezza.\n'
                'La fede guarda avanti alle [promesse] di Dio.\n'
                'Senza fede è impossibile [piacere] a Dio.',
            ),
            'fr': (
                'Marcher par la Foi',
                'Notes de Prédication du Dimanche',
                'La foi, c’est faire [confiance] quand nous ne voyons pas.\n'
                'La foi demande de l’[obéissance] même dans l’incertitude.\n'
                'La foi regarde vers les [promesses] de Dieu.\n'
                'Sans la foi, il est impossible d’être [agréable] à Dieu.',
            ),
            'es': (
                'Caminando por Fe',
                'Notas del Sermón Dominical',
                'La fe es [confiar] cuando no podemos ver.\n'
                'La fe requiere [obediencia] aun en la incertidumbre.\n'
                'La fe mira hacia las [promesas] de Dios.\n'
                'Sin fe es imposible [agradar] a Dios.',
            ),
        }

        for lang, (title, subtitle, markup) in notes_translations.items():
            SermonNoteTemplateTranslation.objects.create(
                template=template,
                language=lang,
                title=title,
                subtitle=subtitle,
                points_markup=markup,
            )

    def _seed_devotionals(self) -> None:
        today = timezone.localdate()
        devotional, _ = DailyDevotional.objects.update_or_create(
            devotional_date=today,
            defaults={
                'verse_reference': '1 Peter 5:7',
                'is_published': True,
            },
        )

        tr_data = {
            'en': {
                'title': 'Trust in God’s Plan',
                'excerpt': 'Even when the path is unclear, we can trust that God is working for our good.',
                'body': (
                    'Life often brings seasons where the next step feels uncertain. Yet Scripture '
                    'reminds us that we do not carry our burdens alone. When we lay our anxieties '
                    'at the feet of Jesus, He replaces our fear with steady peace and guides our steps.'
                ),
                'verse_text': 'Cast all your anxiety on Him because He cares for you.',
                'prayer_prompt': 'Lord, I surrender my worries to You today and trust Your faithful care.',
            },
            'it': {
                'title': 'Confida nel Piano di Dio',
                'excerpt': 'Anche quando il sentiero non è chiaro, possiamo confidare che Dio opera per il nostro bene.',
                'body': (
                    'La vita porta spesso stagioni in cui il prossimo passo sembra incerto. Eppure la '
                    'Scrittura ci ricorda che non portiamo i nostri pesi da soli. Quando affidiamo le '
                    'nostre ansie a Gesù, Egli sostituisce la paura con la Sua pace.'
                ),
                'verse_text': 'Gettando su di Lui ogni vostra preoccupazione, perché Egli ha cura di voi.',
                'prayer_prompt': 'Signore, oggi affido a Te le mie preoccupazioni e confido nella Tua fedeltà.',
            },
            'fr': {
                'title': 'Confiance dans le Plan de Dieu',
                'excerpt': 'Même lorsque le chemin semble flou, Dieu agit toujours pour notre bien.',
                'body': (
                    'La vie traverse parfois des saisons où la prochaine étape paraît incertaine. '
                    'Pourtant, l’Écriture nous rappelle que nous ne portons pas nos fardeaux seuls. '
                    'En déposant nos soucis aux pieds de Jésus, Il nous accorde Sa paix.'
                ),
                'verse_text': 'Déchargez-vous sur Lui de tous vos soucis, car Lui-même prend soin de vous.',
                'prayer_prompt': 'Seigneur, je Te remets mes inquiétudes aujourd’hui et je mets ma confiance en Toi.',
            },
            'es': {
                'title': 'Confía en el Plan de Dios',
                'excerpt': 'Incluso cuando el camino no es claro, podemos confiar en que Dios obra para nuestro bien.',
                'body': (
                    'La vida trae temporadas donde el siguiente paso parece incierto. Sin embargo, las '
                    'Escrituras nos recuerdan que no cargamos nuestras preocupaciones solos. Al entregar '
                    'nuestra ansiedad a Jesús, Él nos llena de Su paz.'
                ),
                'verse_text': 'Echando toda vuestra ansiedad sobre Él, porque Él tiene cuidado de vosotros.',
                'prayer_prompt': 'Señor, hoy entrego mis preocupaciones en Tus manos y confío en Tu cuidado fiel.',
            },
        }

        for lang, fields in tr_data.items():
            DailyDevotionalTranslation.objects.update_or_create(
                devotional=devotional,
                language=lang,
                defaults=fields,
            )
