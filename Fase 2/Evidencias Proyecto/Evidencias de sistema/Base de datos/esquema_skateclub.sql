-- Esquema físico de SkateClub (PostgreSQL 15/16 + PostGIS), solo estructura.
-- Generado con pg_dump --schema-only desde una base nueva creada con scripts/init_local_db.py (el mismo
-- script que usa el pipeline de CI) más el DDL del módulo de noticias. 29 tablas · 53 índices · 23 FK.



-- Name: postgis; Type: EXTENSION; Schema: -; Owner: -

CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;

-- Name: EXTENSION postgis; Type: COMMENT; Schema: -; Owner: -

COMMENT ON EXTENSION postgis IS 'PostGIS geometry and geography spatial types and functions';

-- Name: ai_chat_usage; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.ai_chat_usage (
    id_usuario integer NOT NULL,
    fecha date NOT NULL,
    preguntas integer DEFAULT 0 NOT NULL,
    input_tokens bigint DEFAULT 0 NOT NULL,
    output_tokens bigint DEFAULT 0 NOT NULL
);

-- Name: amistades; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.amistades (
    id_amistad integer NOT NULL,
    solicitante_id integer,
    receptor_id integer,
    estado character varying(20) DEFAULT 'pendiente'::character varying,
    fecha_solicitud timestamp without time zone DEFAULT now(),
    fecha_respuesta timestamp without time zone
);

-- Name: amistades_id_amistad_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.amistades_id_amistad_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: amistades_id_amistad_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.amistades_id_amistad_seq OWNED BY public.amistades.id_amistad;

-- Name: calificaciones; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.calificaciones (
    id_calificacion integer NOT NULL,
    id_spot integer,
    id_usuario integer,
    estrellas integer,
    fecha timestamp without time zone DEFAULT now()
);

-- Name: calificaciones_id_calificacion_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.calificaciones_id_calificacion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: calificaciones_id_calificacion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.calificaciones_id_calificacion_seq OWNED BY public.calificaciones.id_calificacion;

-- Name: comentarios; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.comentarios (
    id_comentario integer NOT NULL,
    id_spot integer,
    id_usuario integer,
    texto text,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

-- Name: comentarios_id_comentario_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.comentarios_id_comentario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: comentarios_id_comentario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.comentarios_id_comentario_seq OWNED BY public.comentarios.id_comentario;

-- Name: contacto_mensajes; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.contacto_mensajes (
    id integer NOT NULL,
    tipo character varying(50) NOT NULL,
    nombre character varying(255) DEFAULT ''::character varying,
    mensaje text NOT NULL,
    leido boolean DEFAULT false,
    fecha_envio timestamp without time zone DEFAULT now()
);

-- Name: contacto_mensajes_id_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.contacto_mensajes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: contacto_mensajes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.contacto_mensajes_id_seq OWNED BY public.contacto_mensajes.id;

-- Name: dias_activos; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.dias_activos (
    id_usuario integer NOT NULL,
    fecha date DEFAULT CURRENT_DATE NOT NULL
);

-- Name: duelos; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.duelos (
    id_duelo integer NOT NULL,
    challenger_id integer,
    opponent_id integer,
    letras_actuales character varying(20) DEFAULT '|'::character varying,
    estado character varying(20) DEFAULT 'pendiente'::character varying,
    ganador character varying(100),
    ganador_id integer,
    fecha_creacion timestamp without time zone DEFAULT now(),
    apuesta integer DEFAULT 5,
    turno_actual integer
);

-- Name: duelos_id_duelo_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.duelos_id_duelo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: duelos_id_duelo_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.duelos_id_duelo_seq OWNED BY public.duelos.id_duelo;

-- Name: email_verification_tokens; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.email_verification_tokens (
    id integer NOT NULL,
    id_usuario integer,
    token text NOT NULL,
    fecha_creacion timestamp without time zone DEFAULT now(),
    verificado boolean DEFAULT false,
    fecha_verificacion timestamp without time zone
);

-- Name: email_verification_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.email_verification_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: email_verification_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.email_verification_tokens_id_seq OWNED BY public.email_verification_tokens.id;

-- Name: evento_preguntas; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.evento_preguntas (
    id_pregunta integer NOT NULL,
    id_evento integer NOT NULL,
    id_usuario integer NOT NULL,
    texto text NOT NULL,
    fecha_creacion timestamp without time zone DEFAULT now(),
    respuesta text,
    fecha_respuesta timestamp without time zone
);

-- Name: evento_preguntas_id_pregunta_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.evento_preguntas_id_pregunta_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: evento_preguntas_id_pregunta_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.evento_preguntas_id_pregunta_seq OWNED BY public.evento_preguntas.id_pregunta;

-- Name: eventos; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.eventos (
    id_evento integer NOT NULL,
    id_creador integer,
    titulo character varying(150) NOT NULL,
    descripcion text,
    ubicacion character varying(200),
    fecha_evento timestamp without time zone NOT NULL,
    imagen text,
    fecha_creacion timestamp without time zone DEFAULT now(),
    id_spot integer
);

-- Name: eventos_id_evento_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.eventos_id_evento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: eventos_id_evento_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.eventos_id_evento_seq OWNED BY public.eventos.id_evento;

-- Name: game_sessions; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.game_sessions (
    id_session integer NOT NULL,
    id_usuario integer,
    session_token character varying(64) NOT NULL,
    fecha_inicio timestamp without time zone DEFAULT now(),
    fecha_expiracion timestamp without time zone NOT NULL,
    score_final integer,
    estado character varying(20) DEFAULT 'active'::character varying,
    ip_address character varying(45)
);

-- Name: game_sessions_id_session_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.game_sessions_id_session_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: game_sessions_id_session_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.game_sessions_id_session_seq OWNED BY public.game_sessions.id_session;

-- Name: insignias; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.insignias (
    id_insignia integer NOT NULL,
    nombre character varying(80) NOT NULL,
    descripcion text DEFAULT ''::text,
    imagen_url text DEFAULT ''::text,
    tipo character varying(40) NOT NULL
);

-- Name: insignias_id_insignia_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.insignias_id_insignia_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: insignias_id_insignia_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.insignias_id_insignia_seq OWNED BY public.insignias.id_insignia;

-- Name: login_sessions; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.login_sessions (
    id integer NOT NULL,
    id_usuario integer,
    fecha_login timestamp without time zone DEFAULT now(),
    plataforma character varying(20) DEFAULT 'app'::character varying
);

-- Name: login_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.login_sessions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: login_sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.login_sessions_id_seq OWNED BY public.login_sessions.id;

-- Name: mensajes; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.mensajes (
    id_mensaje integer NOT NULL,
    id_remitente integer,
    id_destinatario integer,
    texto text,
    leido boolean DEFAULT false,
    fecha_envio timestamp without time zone DEFAULT now()
);

-- Name: mensajes_id_mensaje_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.mensajes_id_mensaje_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: mensajes_id_mensaje_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.mensajes_id_mensaje_seq OWNED BY public.mensajes.id_mensaje;

-- Name: noticias; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.noticias (
    id_noticia integer NOT NULL,
    titulo text NOT NULL,
    resumen text DEFAULT ''::text,
    url text NOT NULL,
    fuente character varying(120) DEFAULT ''::character varying,
    imagen text,
    categoria character varying(30) DEFAULT 'nacional'::character varying,
    fecha_publicacion timestamp with time zone,
    creado_en timestamp with time zone DEFAULT now(),
    id_post integer
);

-- Name: noticias_id_noticia_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.noticias_id_noticia_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: noticias_id_noticia_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.noticias_id_noticia_seq OWNED BY public.noticias.id_noticia;

-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.password_reset_tokens (
    id integer NOT NULL,
    id_usuario integer,
    token text NOT NULL,
    fecha_creacion timestamp without time zone DEFAULT now(),
    fecha_expiracion timestamp without time zone NOT NULL,
    usado boolean DEFAULT false,
    fecha_uso timestamp without time zone
);

-- Name: password_reset_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.password_reset_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: password_reset_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.password_reset_tokens_id_seq OWNED BY public.password_reset_tokens.id;

-- Name: post_comments; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.post_comments (
    id_comment integer NOT NULL,
    id_post integer,
    id_usuario integer,
    texto text NOT NULL,
    fecha timestamp without time zone DEFAULT now()
);

-- Name: post_comments_id_comment_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.post_comments_id_comment_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: post_comments_id_comment_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.post_comments_id_comment_seq OWNED BY public.post_comments.id_comment;

-- Name: post_likes; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.post_likes (
    id_like integer NOT NULL,
    id_post integer,
    id_usuario integer,
    fecha timestamp without time zone DEFAULT now()
);

-- Name: post_likes_id_like_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.post_likes_id_like_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: post_likes_id_like_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.post_likes_id_like_seq OWNED BY public.post_likes.id_like;

-- Name: posts; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.posts (
    id_post integer NOT NULL,
    id_usuario integer,
    texto text NOT NULL,
    imagen text,
    tipo character varying(50) DEFAULT 'general'::character varying,
    likes_count integer DEFAULT 0,
    comments_count integer DEFAULT 0,
    fecha_creacion timestamp without time zone DEFAULT now(),
    instagram_url text DEFAULT ''::text
);

-- Name: posts_id_post_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.posts_id_post_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: posts_id_post_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.posts_id_post_seq OWNED BY public.posts.id_post;

-- Name: productos_estrella; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.productos_estrella (
    id_producto integer NOT NULL,
    id_tienda integer NOT NULL,
    nombre character varying(100) NOT NULL,
    imagen_url text DEFAULT ''::text,
    precio character varying(40) DEFAULT ''::character varying
);

-- Name: productos_estrella_id_producto_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.productos_estrella_id_producto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: productos_estrella_id_producto_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.productos_estrella_id_producto_seq OWNED BY public.productos_estrella.id_producto;

-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.refresh_tokens (
    id integer NOT NULL,
    id_usuario integer NOT NULL,
    token_hash character varying(64) NOT NULL,
    expira_en timestamp without time zone NOT NULL,
    revocado_en timestamp without time zone,
    reemplazado_por character varying(64),
    creado_en timestamp without time zone DEFAULT now(),
    plataforma character varying(20) DEFAULT 'app'::character varying
);

-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.refresh_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.refresh_tokens_id_seq OWNED BY public.refresh_tokens.id;

-- Name: reward_delivery_tokens; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.reward_delivery_tokens (
    id integer NOT NULL,
    id_claim integer,
    token character varying(6) NOT NULL,
    fecha_expiracion timestamp without time zone NOT NULL,
    usado boolean DEFAULT false
);

-- Name: reward_delivery_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.reward_delivery_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: reward_delivery_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.reward_delivery_tokens_id_seq OWNED BY public.reward_delivery_tokens.id;

-- Name: rewards; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.rewards (
    id_reward integer NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion text,
    imagen text,
    costo_puntos integer NOT NULL,
    marca character varying(100),
    stock integer DEFAULT 0,
    activo boolean DEFAULT true,
    fecha_creacion timestamp without time zone DEFAULT now(),
    id_usuario_local integer,
    instrucciones_canje text DEFAULT ''::text
);

-- Name: rewards_id_reward_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.rewards_id_reward_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: rewards_id_reward_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.rewards_id_reward_seq OWNED BY public.rewards.id_reward;

-- Name: spots; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.spots (
    id_spot integer NOT NULL,
    nombre character varying(100),
    descripcion text,
    tipo character varying(50),
    ubicacion character varying(100),
    image text,
    coordenadas public.geometry,
    imagenes text[] DEFAULT '{}'::text[],
    id_creador integer,
    dificultad integer,
    horarios text,
    region text,
    comuna text
);

-- Name: spots_id_spot_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.spots_id_spot_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: spots_id_spot_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.spots_id_spot_seq OWNED BY public.spots.id_spot;

-- Name: tiendas_asociadas; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.tiendas_asociadas (
    id_tienda integer NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion text DEFAULT ''::text,
    logo_url text DEFAULT ''::text,
    url_tienda text NOT NULL,
    activa boolean DEFAULT true,
    orden integer DEFAULT 0
);

-- Name: tiendas_asociadas_id_tienda_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.tiendas_asociadas_id_tienda_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: tiendas_asociadas_id_tienda_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.tiendas_asociadas_id_tienda_seq OWNED BY public.tiendas_asociadas.id_tienda;

-- Name: transacciones_puntos; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.transacciones_puntos (
    id_transaccion integer NOT NULL,
    id_usuario integer,
    cantidad integer,
    tipo_transaccion character varying(50),
    descripcion text,
    fecha_creacion timestamp without time zone DEFAULT now()
);

-- Name: transacciones_puntos_id_transaccion_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.transacciones_puntos_id_transaccion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: transacciones_puntos_id_transaccion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.transacciones_puntos_id_transaccion_seq OWNED BY public.transacciones_puntos.id_transaccion;

-- Name: user_rewards; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.user_rewards (
    id_claim integer NOT NULL,
    id_usuario integer,
    id_reward integer,
    fecha_canje timestamp without time zone DEFAULT now(),
    estado character varying(20) DEFAULT 'pendiente'::character varying,
    codigo_canje character varying(20),
    fecha_entrega timestamp without time zone,
    entregado_por integer
);

-- Name: user_rewards_id_claim_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.user_rewards_id_claim_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: user_rewards_id_claim_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.user_rewards_id_claim_seq OWNED BY public.user_rewards.id_claim;

-- Name: usuario_insignias; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.usuario_insignias (
    id_usuario integer NOT NULL,
    id_insignia integer NOT NULL,
    fecha_obtenida timestamp without time zone DEFAULT now()
);

-- Name: usuarios; Type: TABLE; Schema: public; Owner: -

CREATE TABLE public.usuarios (
    id_usuario integer NOT NULL,
    nickname character varying(50) NOT NULL,
    password text DEFAULT '1234'::text,
    email character varying(100) DEFAULT 'skater@mail.com'::character varying,
    avatar text,
    edad integer,
    comuna character varying(100),
    crew character varying(100),
    stance character varying(20) DEFAULT 'Regular'::character varying,
    trayectoria character varying(50),
    saldo_puntos integer DEFAULT 0,
    ubicacion_actual public.geometry,
    es_premium boolean DEFAULT false,
    visible boolean DEFAULT true,
    ultima_conexion timestamp without time zone,
    total_retos integer DEFAULT 0,
    retos_ganados integer DEFAULT 0,
    retos_perdidos integer DEFAULT 0,
    puntos_actuales integer DEFAULT 0,
    puntos_historicos integer DEFAULT 0,
    ultima_fecha_juego date,
    racha_actual integer DEFAULT 0,
    mejor_racha integer DEFAULT 0,
    mejor_puntaje integer DEFAULT 0,
    es_admin boolean DEFAULT false,
    fecha_registro timestamp without time zone DEFAULT now(),
    password_hash text,
    email_verificado boolean DEFAULT false,
    fecha_verificacion timestamp without time zone,
    es_vendedor boolean DEFAULT false,
    marca_vendedor character varying(100) DEFAULT ''::character varying,
    creditos integer DEFAULT 30,
    es_local boolean DEFAULT false,
    google_id character varying(255)
);

-- Name: usuarios_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: -

CREATE SEQUENCE public.usuarios_id_usuario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

-- Name: usuarios_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -

ALTER SEQUENCE public.usuarios_id_usuario_seq OWNED BY public.usuarios.id_usuario;

-- Name: amistades id_amistad; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.amistades ALTER COLUMN id_amistad SET DEFAULT nextval('public.amistades_id_amistad_seq'::regclass);

-- Name: calificaciones id_calificacion; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.calificaciones ALTER COLUMN id_calificacion SET DEFAULT nextval('public.calificaciones_id_calificacion_seq'::regclass);

-- Name: comentarios id_comentario; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.comentarios ALTER COLUMN id_comentario SET DEFAULT nextval('public.comentarios_id_comentario_seq'::regclass);

-- Name: contacto_mensajes id; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.contacto_mensajes ALTER COLUMN id SET DEFAULT nextval('public.contacto_mensajes_id_seq'::regclass);

-- Name: duelos id_duelo; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.duelos ALTER COLUMN id_duelo SET DEFAULT nextval('public.duelos_id_duelo_seq'::regclass);

-- Name: email_verification_tokens id; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.email_verification_tokens ALTER COLUMN id SET DEFAULT nextval('public.email_verification_tokens_id_seq'::regclass);

-- Name: evento_preguntas id_pregunta; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.evento_preguntas ALTER COLUMN id_pregunta SET DEFAULT nextval('public.evento_preguntas_id_pregunta_seq'::regclass);

-- Name: eventos id_evento; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.eventos ALTER COLUMN id_evento SET DEFAULT nextval('public.eventos_id_evento_seq'::regclass);

-- Name: game_sessions id_session; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.game_sessions ALTER COLUMN id_session SET DEFAULT nextval('public.game_sessions_id_session_seq'::regclass);

-- Name: insignias id_insignia; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.insignias ALTER COLUMN id_insignia SET DEFAULT nextval('public.insignias_id_insignia_seq'::regclass);

-- Name: login_sessions id; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.login_sessions ALTER COLUMN id SET DEFAULT nextval('public.login_sessions_id_seq'::regclass);

-- Name: mensajes id_mensaje; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.mensajes ALTER COLUMN id_mensaje SET DEFAULT nextval('public.mensajes_id_mensaje_seq'::regclass);

-- Name: noticias id_noticia; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.noticias ALTER COLUMN id_noticia SET DEFAULT nextval('public.noticias_id_noticia_seq'::regclass);

-- Name: password_reset_tokens id; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.password_reset_tokens ALTER COLUMN id SET DEFAULT nextval('public.password_reset_tokens_id_seq'::regclass);

-- Name: post_comments id_comment; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.post_comments ALTER COLUMN id_comment SET DEFAULT nextval('public.post_comments_id_comment_seq'::regclass);

-- Name: post_likes id_like; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.post_likes ALTER COLUMN id_like SET DEFAULT nextval('public.post_likes_id_like_seq'::regclass);

-- Name: posts id_post; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.posts ALTER COLUMN id_post SET DEFAULT nextval('public.posts_id_post_seq'::regclass);

-- Name: productos_estrella id_producto; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.productos_estrella ALTER COLUMN id_producto SET DEFAULT nextval('public.productos_estrella_id_producto_seq'::regclass);

-- Name: refresh_tokens id; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('public.refresh_tokens_id_seq'::regclass);

-- Name: reward_delivery_tokens id; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.reward_delivery_tokens ALTER COLUMN id SET DEFAULT nextval('public.reward_delivery_tokens_id_seq'::regclass);

-- Name: rewards id_reward; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.rewards ALTER COLUMN id_reward SET DEFAULT nextval('public.rewards_id_reward_seq'::regclass);

-- Name: spots id_spot; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.spots ALTER COLUMN id_spot SET DEFAULT nextval('public.spots_id_spot_seq'::regclass);

-- Name: tiendas_asociadas id_tienda; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.tiendas_asociadas ALTER COLUMN id_tienda SET DEFAULT nextval('public.tiendas_asociadas_id_tienda_seq'::regclass);

-- Name: transacciones_puntos id_transaccion; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.transacciones_puntos ALTER COLUMN id_transaccion SET DEFAULT nextval('public.transacciones_puntos_id_transaccion_seq'::regclass);

-- Name: user_rewards id_claim; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.user_rewards ALTER COLUMN id_claim SET DEFAULT nextval('public.user_rewards_id_claim_seq'::regclass);

-- Name: usuarios id_usuario; Type: DEFAULT; Schema: public; Owner: -

ALTER TABLE ONLY public.usuarios ALTER COLUMN id_usuario SET DEFAULT nextval('public.usuarios_id_usuario_seq'::regclass);

-- Name: ai_chat_usage ai_chat_usage_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.ai_chat_usage
    ADD CONSTRAINT ai_chat_usage_pkey PRIMARY KEY (id_usuario, fecha);

-- Name: amistades amistades_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.amistades
    ADD CONSTRAINT amistades_pkey PRIMARY KEY (id_amistad);

-- Name: amistades amistades_solicitante_id_receptor_id_key; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.amistades
    ADD CONSTRAINT amistades_solicitante_id_receptor_id_key UNIQUE (solicitante_id, receptor_id);

-- Name: calificaciones calificaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.calificaciones
    ADD CONSTRAINT calificaciones_pkey PRIMARY KEY (id_calificacion);

-- Name: comentarios comentarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.comentarios
    ADD CONSTRAINT comentarios_pkey PRIMARY KEY (id_comentario);

-- Name: contacto_mensajes contacto_mensajes_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.contacto_mensajes
    ADD CONSTRAINT contacto_mensajes_pkey PRIMARY KEY (id);

-- Name: dias_activos dias_activos_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.dias_activos
    ADD CONSTRAINT dias_activos_pkey PRIMARY KEY (id_usuario, fecha);

-- Name: duelos duelos_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.duelos
    ADD CONSTRAINT duelos_pkey PRIMARY KEY (id_duelo);

-- Name: email_verification_tokens email_verification_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.email_verification_tokens
    ADD CONSTRAINT email_verification_tokens_pkey PRIMARY KEY (id);

-- Name: email_verification_tokens email_verification_tokens_token_key; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.email_verification_tokens
    ADD CONSTRAINT email_verification_tokens_token_key UNIQUE (token);

-- Name: evento_preguntas evento_preguntas_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.evento_preguntas
    ADD CONSTRAINT evento_preguntas_pkey PRIMARY KEY (id_pregunta);

-- Name: eventos eventos_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.eventos
    ADD CONSTRAINT eventos_pkey PRIMARY KEY (id_evento);

-- Name: game_sessions game_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.game_sessions
    ADD CONSTRAINT game_sessions_pkey PRIMARY KEY (id_session);

-- Name: game_sessions game_sessions_session_token_key; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.game_sessions
    ADD CONSTRAINT game_sessions_session_token_key UNIQUE (session_token);

-- Name: insignias insignias_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.insignias
    ADD CONSTRAINT insignias_pkey PRIMARY KEY (id_insignia);

-- Name: login_sessions login_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.login_sessions
    ADD CONSTRAINT login_sessions_pkey PRIMARY KEY (id);

-- Name: mensajes mensajes_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.mensajes
    ADD CONSTRAINT mensajes_pkey PRIMARY KEY (id_mensaje);

-- Name: noticias noticias_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.noticias
    ADD CONSTRAINT noticias_pkey PRIMARY KEY (id_noticia);

-- Name: noticias noticias_url_key; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.noticias
    ADD CONSTRAINT noticias_url_key UNIQUE (url);

-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (id);

-- Name: password_reset_tokens password_reset_tokens_token_key; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_token_key UNIQUE (token);

-- Name: post_comments post_comments_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.post_comments
    ADD CONSTRAINT post_comments_pkey PRIMARY KEY (id_comment);

-- Name: post_likes post_likes_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.post_likes
    ADD CONSTRAINT post_likes_pkey PRIMARY KEY (id_like);

-- Name: post_likes post_likes_unique; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.post_likes
    ADD CONSTRAINT post_likes_unique UNIQUE (id_post, id_usuario);

-- Name: posts posts_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_pkey PRIMARY KEY (id_post);

-- Name: productos_estrella productos_estrella_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.productos_estrella
    ADD CONSTRAINT productos_estrella_pkey PRIMARY KEY (id_producto);

-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);

-- Name: refresh_tokens refresh_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_hash_key UNIQUE (token_hash);

-- Name: reward_delivery_tokens reward_delivery_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.reward_delivery_tokens
    ADD CONSTRAINT reward_delivery_tokens_pkey PRIMARY KEY (id);

-- Name: rewards rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.rewards
    ADD CONSTRAINT rewards_pkey PRIMARY KEY (id_reward);

-- Name: spots spots_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.spots
    ADD CONSTRAINT spots_pkey PRIMARY KEY (id_spot);

-- Name: tiendas_asociadas tiendas_asociadas_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.tiendas_asociadas
    ADD CONSTRAINT tiendas_asociadas_pkey PRIMARY KEY (id_tienda);

-- Name: transacciones_puntos transacciones_puntos_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.transacciones_puntos
    ADD CONSTRAINT transacciones_puntos_pkey PRIMARY KEY (id_transaccion);

-- Name: calificaciones unique_calificacion; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.calificaciones
    ADD CONSTRAINT unique_calificacion UNIQUE (id_spot, id_usuario);

-- Name: user_rewards user_rewards_codigo_canje_key; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.user_rewards
    ADD CONSTRAINT user_rewards_codigo_canje_key UNIQUE (codigo_canje);

-- Name: user_rewards user_rewards_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.user_rewards
    ADD CONSTRAINT user_rewards_pkey PRIMARY KEY (id_claim);

-- Name: usuario_insignias usuario_insignias_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.usuario_insignias
    ADD CONSTRAINT usuario_insignias_pkey PRIMARY KEY (id_usuario, id_insignia);

-- Name: usuarios usuarios_nickname_key; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_nickname_key UNIQUE (nickname);

-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id_usuario);

-- Name: idx_delivery_tokens_claim; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_delivery_tokens_claim ON public.reward_delivery_tokens USING btree (id_claim);

-- Name: idx_email_tokens_token; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_email_tokens_token ON public.email_verification_tokens USING btree (token);

-- Name: idx_email_tokens_usuario; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_email_tokens_usuario ON public.email_verification_tokens USING btree (id_usuario);

-- Name: idx_evento_preguntas_evento; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_evento_preguntas_evento ON public.evento_preguntas USING btree (id_evento);

-- Name: idx_login_sessions_fecha; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_login_sessions_fecha ON public.login_sessions USING btree (fecha_login DESC);

-- Name: idx_login_sessions_usuario; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_login_sessions_usuario ON public.login_sessions USING btree (id_usuario);

-- Name: idx_password_tokens_token; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_password_tokens_token ON public.password_reset_tokens USING btree (token);

-- Name: idx_password_tokens_usuario; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_password_tokens_usuario ON public.password_reset_tokens USING btree (id_usuario);

-- Name: idx_refresh_tokens_expira; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_refresh_tokens_expira ON public.refresh_tokens USING btree (expira_en);

-- Name: idx_refresh_tokens_hash; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_refresh_tokens_hash ON public.refresh_tokens USING btree (token_hash);

-- Name: idx_refresh_tokens_usuario; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_refresh_tokens_usuario ON public.refresh_tokens USING btree (id_usuario);

-- Name: idx_spots_coordenadas_gist; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_spots_coordenadas_gist ON public.spots USING gist (coordenadas);

-- Name: idx_usuarios_puntos; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_usuarios_puntos ON public.usuarios USING btree (puntos_actuales DESC);

-- Name: idx_usuarios_ubicacion_gist; Type: INDEX; Schema: public; Owner: -

CREATE INDEX idx_usuarios_ubicacion_gist ON public.usuarios USING gist (ubicacion_actual);

-- Name: ai_chat_usage ai_chat_usage_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.ai_chat_usage
    ADD CONSTRAINT ai_chat_usage_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: amistades amistades_receptor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.amistades
    ADD CONSTRAINT amistades_receptor_id_fkey FOREIGN KEY (receptor_id) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: amistades amistades_solicitante_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.amistades
    ADD CONSTRAINT amistades_solicitante_id_fkey FOREIGN KEY (solicitante_id) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: calificaciones calificaciones_id_spot_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.calificaciones
    ADD CONSTRAINT calificaciones_id_spot_fkey FOREIGN KEY (id_spot) REFERENCES public.spots(id_spot) ON DELETE CASCADE;

-- Name: calificaciones calificaciones_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.calificaciones
    ADD CONSTRAINT calificaciones_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: dias_activos dias_activos_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.dias_activos
    ADD CONSTRAINT dias_activos_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: email_verification_tokens email_verification_tokens_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.email_verification_tokens
    ADD CONSTRAINT email_verification_tokens_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: evento_preguntas evento_preguntas_id_evento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.evento_preguntas
    ADD CONSTRAINT evento_preguntas_id_evento_fkey FOREIGN KEY (id_evento) REFERENCES public.eventos(id_evento) ON DELETE CASCADE;

-- Name: evento_preguntas evento_preguntas_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.evento_preguntas
    ADD CONSTRAINT evento_preguntas_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: eventos eventos_id_creador_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.eventos
    ADD CONSTRAINT eventos_id_creador_fkey FOREIGN KEY (id_creador) REFERENCES public.usuarios(id_usuario);

-- Name: transacciones_puntos fk_usuario; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.transacciones_puntos
    ADD CONSTRAINT fk_usuario FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario);

-- Name: game_sessions game_sessions_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.game_sessions
    ADD CONSTRAINT game_sessions_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario);

-- Name: login_sessions login_sessions_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.login_sessions
    ADD CONSTRAINT login_sessions_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: password_reset_tokens password_reset_tokens_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: productos_estrella productos_estrella_id_tienda_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.productos_estrella
    ADD CONSTRAINT productos_estrella_id_tienda_fkey FOREIGN KEY (id_tienda) REFERENCES public.tiendas_asociadas(id_tienda) ON DELETE CASCADE;

-- Name: refresh_tokens refresh_tokens_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;

-- Name: reward_delivery_tokens reward_delivery_tokens_id_claim_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.reward_delivery_tokens
    ADD CONSTRAINT reward_delivery_tokens_id_claim_fkey FOREIGN KEY (id_claim) REFERENCES public.user_rewards(id_claim) ON DELETE CASCADE;

-- Name: rewards rewards_id_usuario_local_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.rewards
    ADD CONSTRAINT rewards_id_usuario_local_fkey FOREIGN KEY (id_usuario_local) REFERENCES public.usuarios(id_usuario);

-- Name: user_rewards user_rewards_entregado_por_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.user_rewards
    ADD CONSTRAINT user_rewards_entregado_por_fkey FOREIGN KEY (entregado_por) REFERENCES public.usuarios(id_usuario);

-- Name: user_rewards user_rewards_id_reward_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.user_rewards
    ADD CONSTRAINT user_rewards_id_reward_fkey FOREIGN KEY (id_reward) REFERENCES public.rewards(id_reward);

-- Name: user_rewards user_rewards_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.user_rewards
    ADD CONSTRAINT user_rewards_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario);

-- Name: usuario_insignias usuario_insignias_id_insignia_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.usuario_insignias
    ADD CONSTRAINT usuario_insignias_id_insignia_fkey FOREIGN KEY (id_insignia) REFERENCES public.insignias(id_insignia) ON DELETE CASCADE;

-- Name: usuario_insignias usuario_insignias_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -

ALTER TABLE ONLY public.usuario_insignias
    ADD CONSTRAINT usuario_insignias_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;


