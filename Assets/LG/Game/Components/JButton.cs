
using System.Collections.Generic;
using DG.Tweening;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using LuaInterface;

namespace LG
{

    public class JButton : GBehaviour, IPointerUpHandler, IPointerDownHandler,
	IDragHandler, IBeginDragHandler, IEndDragHandler,
	IPointerEnterHandler, IPointerExitHandler
	{
        public enum ButtonState
        {
            NORMAL = 1,
            /// <summary>
            /// 按下时
            /// </summary>
            PRESS = 2,
            /// <summary>
            /// 禁用时
            /// </summary>
            DISABLE = 3,
        }

        private ButtonState state;
        public ButtonState State
        {
            get { return state; }
            set
            {
                state = value;
            }
        }

        /// <summary>
        /// 点击显示图片
        /// </summary>
        public Image PressChangeImage;
        public CanvasGroup PressChangeAlpha;
        public Color PressChangeColor = new Color(255, 255, 255, 255);
        public bool DoColor = false;
        public Text TextChangeColor;
        public Text TextToWhite;
        public Text TextToBlack;
        public bool DoScale = true;
        public Material DisableMaterial;
        public Material EnableMaterial;
        public Material ChangeMaterial;
        public float ScaleDur = .1f;

        public bool IgnoreLock = false;


		public float ClickThreshold = .1f;

        public float LongPressThreshold = .3f;


		private float pTick;
		public float PressThreshold = .03f;

        public float ImageAlphaThreshold = 0f;

		private Vector3 mouseStartPosition;

        //public float DragThreshold = .3f;
        private float pressTick;
        private bool pressing;
		public bool Pressing { get { return pressing; } set { pressing = value; } }
		private bool dragStarted;
        private bool longPressStarted;

        private bool inited;


        private const float SQR_THRESHOLD = 1000f;

        private static readonly Vector3 Scale1 = Vector3.one;
        private static readonly Vector3 Scale2 = new Vector3(.9f, .9f);


        public Vector3 offset;



        // private Vector2 startPos;
        public UnityAction<GameObject> AddtionAction { get; set; }
        public UnityAction<GameObject> ReplaceClickAction { get; set; }


        public UnityAction<GameObject> OnClick;
        public LuaFunction _OnClickluafunc;
        //public UnityAction<GameObject> OnDragStart;
        public LuaFunction _OnDragStartluafunc;
        //public UnityAction<GameObject> OnDraging;
        public LuaFunction _OnDragingluafunc;
        //public UnityAction<GameObject> OnDragEnd;
        public LuaFunction _OnDragEndluafunc;
        //public UnityAction<GameObject> OnPressDown;
        public LuaFunction _OnPressDownluafunc;
        //public UnityAction<GameObject> OnLongPressDown;
        public LuaFunction _OnLongPressDownluafunc;
        //public UnityAction<GameObject> OnLongPressUp;
        public LuaFunction _OnLongPressUpluafunc;
        //public UnityAction<GameObject> OnTouchDownAction;
        public LuaFunction _OnTouchDownActionluafunc;
        //public UnityAction<GameObject> OnTouchUpAction;
        public LuaFunction _OnTouchUpActionluafunc;



        public int FilterId { get; set; }

        private Tweener tweener;

        private Image image;

		public string click_se;


		private bool OnHover = false;
		private ScrollRect ScrollRectParent;

		bool canMakeLongPress = true;

        private LuaFunction _tutodelegate;
        private LuaFunction _afer_click_delegate;

        private bool replace_forever = false;
        private LuaFunction _replacedelegate;

		public Image Image
        {
            get
            {
                if (image == null)
                {
                    image = gameObject.GetComponent<Image>();
                }

                return image;
            }
        }

        private Text lb;
        public Text Lb
        {
            get
            {
                if (lb != null) return lb;
               // for (var i = 0; i < atlas.childCount; i++)
                var i = 0;
                while (true)
                {
                    var c = transform.GetChild(i);
                    if (c == null) break;
                    var txt = c.GetComponent<Text>();
                    if (txt != null)
                    {
                        lb = txt;
                        return lb;
                    }
                    i++;
                }
                return null;
            }
        }

        Vector3 oldPos;
        private void Awake()
        {
            oldPos = transform.localPosition;


			//Debug.LogError(GetComponentInParent<ScrollRect>() != null);

			if (GetComponentInParent<ScrollRect>() != null)
				ScrollRectParent = GetComponentInParent<ScrollRect>();


            if (Image != null)
            {
                var sprite = image.sprite;
                // Unity 6 validates the texture even when assigning a zero threshold.
                // Unreadable or Crunch textures keep the Image default (rectangular hits).
                if (sprite == null || (sprite.texture != null && sprite.texture.isReadable
                    && !UnityEngine.Experimental.Rendering.GraphicsFormatUtility.IsCrunchFormat(sprite.texture.format)))
                {
                    image.alphaHitTestMinimumThreshold = ImageAlphaThreshold;
                }
            }

		}


		public override void Init()
        {
            if (inited) return;
            //var ts = GetComponents<QuickTouch>();
            inited = true;

		}


		private void ValidClick()
        {


			// Debug.Log("Click");
			if (pressTick > LongPressThreshold)
			{
                // Debug.Log("Greater than LongPressThreshold");
				return;
			}

			if (longPressStarted) {
                // Debug.Log("long press started");
				return;
            }

			//if (!OnHover)
			//	return;

			if (dragStarted){
                // Debug.Log("drag Started");
				return;
            }




			//if (ScrollRectParent != null)
			//{
			//if ((Input.mousePosition - mouseStartPosition).sqrMagnitude > SQR_THRESHOLD)
			//{
			//	return;
			//}
			//}



			var call = ReplaceClickAction;
            ReplaceClickAction = null;
            if (call != null)
            {
                call(gameObject);
                return;
            }

            /*if (OnClick != null)
            {

                if (this._tutodelegate != null)
                {
                    LuaFunction _tutod = this._tutodelegate;
                    this._tutodelegate = null;
                    _tutod.Call(gameObject);
                }

                if (this._replacedelegate != null) {//lua 替換
                    LuaFunction _replacedelegate = this._replacedelegate;
                    if (!this.replace_forever) {
                        this._replacedelegate = null;
                    }
                    _replacedelegate.Call(gameObject);
                    return;
                }

                if (AddtionAction != null)
                {
                    AddtionAction(gameObject);
                    AddtionAction = null;
                }
                OnClick.Invoke(gameObject);
               
            }*/
            InvokeOnclick();
        }

        public void InvokeOnclick() {
            if (OnClick != null) {
                OnClick.Invoke(this.gameObject);
                return;
            }

            if (_OnClickluafunc != null)
            {

                if (this._tutodelegate != null)
                {
                    LuaFunction _tutod = this._tutodelegate;
                    this._tutodelegate = null;
                    _tutod.Call(gameObject);
                }

                if (this._replacedelegate != null)
                {//lua 替換
                    LuaFunction _replacedelegate = this._replacedelegate;
                    if (!this.replace_forever)
                    {
                        this._replacedelegate = null;
                    }
                    _replacedelegate.Call(gameObject);
                    return;
                }

                if (AddtionAction != null)
                {
                    AddtionAction(gameObject);
                    AddtionAction = null;
                }
                _OnClickluafunc.Call(gameObject);


                if (this._afer_click_delegate != null) {
                    LuaFunction _tutod = this._afer_click_delegate;
                    this._afer_click_delegate = null;
                    _tutod.Call(gameObject);
                }
            }
        }


        /*
         
        public UnityAction<GameObject> AddtionAction { get; set; }
        public UnityAction<GameObject> ReplaceClickAction { get; set; }
        public UnityAction<GameObject> OnClick;
        public UnityAction<GameObject> OnDragStart;
        public UnityAction<GameObject> OnDraging;
        public UnityAction<GameObject> OnDragEnd;
		public UnityAction<GameObject> OnPressDown;
		public UnityAction<GameObject> OnLongPressDown;
        public UnityAction<GameObject> OnLongPressUp;
        public UnityAction<GameObject> OnTouchDownAction;
        public UnityAction<GameObject> OnTouchUpAction;
             */
        public void SetOnClickLuaCallback(LuaFunction _lunfunc)
        {
            this._OnClickluafunc = _lunfunc;

            // _lunfunc.AddRef();
             /*OnClick = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }
        public void SetOnDragStartLuaCallback(LuaFunction _lunfunc)
        {
            this._OnDragStartluafunc = _lunfunc;

           // _lunfunc.AddRef();
            /*OnDragStart = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }
        public void SetOnDragingLuaCallback(LuaFunction _lunfunc)
        {
            this._OnDragingluafunc = _lunfunc;
            //_lunfunc.AddRef();
            /*OnDraging = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }
        public void SetOnDragEndLuaCallback(LuaFunction _lunfunc)
        {
            //_lunfunc.AddRef();
            this._OnDragEndluafunc = _lunfunc;
            /*
            OnDragEnd = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }
        public void SetOnPressDownLuaCallback(LuaFunction _lunfunc)
        {
            //_lunfunc.AddRef();
            this._OnPressDownluafunc = _lunfunc;
            /*OnPressDown = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }
        public void SetOnLongPressDownLuaCallback(LuaFunction _lunfunc)
        {
            // _lunfunc.AddRef();
            this._OnLongPressDownluafunc = _lunfunc;
            /*OnLongPressDown = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }
        public void SetOnLongPressUpCallback(LuaFunction _lunfunc)
        {
            // _lunfunc.AddRef();
            this._OnLongPressUpluafunc = _lunfunc;
            /*OnLongPressUp = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }
        public void SetOnTouchDownActionLuaCallback(LuaFunction _lunfunc)
        {
            // _lunfunc.AddRef();
            this._OnTouchDownActionluafunc = _lunfunc;
            /*OnTouchDownAction = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }
        public void SeOnTouchUpActionLuaCallback(LuaFunction _lunfunc)
        {
            // _lunfunc.AddRef();
            this._OnTouchUpActionluafunc = _lunfunc;
            /*OnTouchUpAction = (go) =>
            {
                _lunfunc.Call(go);
            };*/
        }

        public void SetTutoCallback(LuaFunction _lunfunc)
        {
            //_lunfunc.AddRef();
            this._tutodelegate = _lunfunc;
        }

        public void SetAfterClickCall(LuaFunction _afer_click_delegate)
        {
            //_afer_click_delegate.AddRef();
            this._afer_click_delegate = _afer_click_delegate;
        }

        public void ReplaceActionWithLuaFunc(LuaFunction _lunfunc,bool forever = false)
        {
            //_lunfunc.AddRef();
            this.replace_forever = forever;
            this._replacedelegate = _lunfunc;
        }

        public bool IsTutoEnable()
        {
            return this.enabled;
        }

        public void TutoDisable()
        {
            this.enabled = false;
        }
        public void TutoEnable()
        {
            this.enabled = true;
        }


        protected void OnDestroy()
        {
            if (tweener != null)
            {
                tweener.Kill();
            }


            DisposeLuaFunc(this._tutodelegate);
            DisposeLuaFunc(this._afer_click_delegate);
            DisposeLuaFunc(this._replacedelegate);



            DisposeLuaFunc(this._OnClickluafunc);
            DisposeLuaFunc(this._OnDragStartluafunc);
            DisposeLuaFunc(this._OnDragingluafunc);
            DisposeLuaFunc(this._OnDragEndluafunc);
            DisposeLuaFunc(this._OnLongPressDownluafunc);
            DisposeLuaFunc(this._OnLongPressUpluafunc);
            DisposeLuaFunc(this._OnTouchDownActionluafunc);
            DisposeLuaFunc(this._OnTouchUpActionluafunc);
            // _OnClickluafunc _OnDragStartluafunc _OnDragingluafunc _OnDragEndluafunc _OnPressDownluafunc _OnLongPressDownluafunc _OnLongPressUpluafunc _OnTouchDownActionluafunc _OnTouchUpActionluafunc

        }

        void DisposeLuaFunc(LuaFunction _lunfunc) {
            if (_lunfunc != null) {
                _lunfunc.Dispose();
            }
        }

        protected void OnEnable()
        {
            if (DisableMaterial != null) {
                this.setMaterial(transform, EnableMaterial);
            }
        }

        protected void OnDisable()
        {
            if (DisableMaterial != null) {
                this.setMaterial(transform, DisableMaterial);
            }
        }

        private void setMaterial(Transform tr, Material mat)
        {
            if (tr.GetComponent<Image>()) {
                tr.GetComponent<Image>().material = mat;
            }

            if (tr.GetComponent<Text>()) {
                tr.GetComponent<Text>().material = mat;
            }

            for (int i = 0; i < tr.childCount; i++) {
                this.setMaterial(tr.GetChild(i), mat);
            }
        }


        private void Down()
        {
            // Debug.Log("down");
            //if (GB.LockUI) return;
            //刚按下
            //Debug.Log(" GB.LockUINum:" + GB.LockUINum);
            if ( ( GB.LockUI   ) && !IgnoreLock)
                return;
            //Debug.Log(" aaaaaaaa:" );

            if (GB.LockUINum != 0 && !IgnoreLock) {
                return;
            }

            if (!string.IsNullOrEmpty(click_se) && !click_se.Equals(""))
            {
				if(SeManager.Instance!=null)
					SeManager.Instance.PlaySe(click_se);
			}
 
                

            pressing = true;
            pressTick = 0f;
			pTick = 0f;
			canMakeLongPress = true;

			mouseStartPosition = Input.mousePosition;
            State = ButtonState.PRESS;

            
            if (_OnTouchDownActionluafunc != null) _OnTouchDownActionluafunc.Call(gameObject);

            if (PressChangeImage != null)
            {
                PressChangeImage.color = new Color(PressChangeImage.color.r, PressChangeImage.color.g, PressChangeImage.color.b, 1);
            }

            if (PressChangeAlpha != null)
            {
                PressChangeAlpha.alpha = 1;
            }

            if (DoColor && transform.GetComponent<Image>() != null)
            {
                Image img = transform.GetComponent<Image>();
                img.color = PressChangeColor;
            }

            if (TextChangeColor != null)
            {
                TextChangeColor.color = new Color(0, 234, 255, 1);
            }

            if (TextToWhite != null)
            {
                TextToWhite.color = new Color(0, 0, 0, 1);
            }

            if (TextToBlack != null)
            {
                TextToBlack.color = new Color(255, 255, 255, 1);
            }

            if (ChangeMaterial != null) {
                this.setMaterial(transform, ChangeMaterial);
            }

            if (offset != new Vector3(0, 0, 0))
            {
                transform.localPosition = oldPos + offset;
            }

            if (DoScale)
            {
                if (tweener != null)
                {
                    tweener.Kill();
                }
                tweener = transform.DOScale(Scale2, ScaleDur);
            }
        }

        private void Up()
        {
            // Debug.Log("up");
	        if (!pressing)
	        {
				dragStarted = false;
		        return;
	        }

            pressing = false;
            //pressTick = 0f;
            //pTick = 0f;
            
            if (_OnTouchUpActionluafunc != null) _OnTouchUpActionluafunc.Call(gameObject);


			if (PressChangeImage != null)
            {
                PressChangeImage.color = new Color(PressChangeImage.color.r, PressChangeImage.color.g, PressChangeImage.color.b, 0);
            }

            if (TextChangeColor != null)
            {
                TextChangeColor.color = new Color(0, 0, 0, 1);
            }

            if (TextToWhite != null)
            {
                TextToWhite.color = new Color(255, 255, 255, 1);
            }

            if (PressChangeAlpha != null)
            {
                PressChangeAlpha.alpha = 0;
            }

            if (DoColor && transform.GetComponent<Image>() != null)
            {
                Image img = transform.GetComponent<Image>();
                img.color = new Color(255, 255, 255, 255);
            }

            if (TextToBlack != null)
            {
                TextToBlack.color = new Color(0, 0, 0, 1);
            }

            if (ChangeMaterial != null) {
                this.setMaterial(transform, EnableMaterial);
            }

            if (tweener != null)
            {
                tweener.Kill();
            }

            if(offset!=new Vector3(0,0,0))
            {
                transform.localPosition = oldPos;
            }

            if (longPressStarted)
            {
                longPressStarted = false;
                
                if (_OnLongPressUpluafunc != null) _OnLongPressUpluafunc.Call(gameObject);
	            if (DoScale)
	            {
		            transform.localScale = Scale1;
	            }
				//tweener = transform.DOScale(Scale1, ScaleDur);
			}
            else
            {
	            if (DoScale)
	            {
		            transform.localScale = Scale1;
	            }

				ValidClick();
				//tweener = transform.DOScale(Scale1, ScaleDur).OnComplete(ValidClick);
            }


	        dragStarted = false;
		}

		public void OnPointerDown(PointerEventData ed)
        {
            Down();
        }

        public void OnPointerUp(PointerEventData ed)
        {
			Up();
        }


        protected void Update()
        {
            if (!pressing) return;
            pressTick += Time.unscaledDeltaTime;
			pTick += Time.unscaledDeltaTime;


			if (pTick > PressThreshold)
			{
				pTick = 0;
                
                if (_OnPressDownluafunc != null) _OnPressDownluafunc.Call(gameObject);
			}

			if ((Input.mousePosition - mouseStartPosition).sqrMagnitude > SQR_THRESHOLD)
			{
				canMakeLongPress = false;
			}


            if (pressTick > LongPressThreshold && (Input.mousePosition - mouseStartPosition).sqrMagnitude < SQR_THRESHOLD)
            {
                if (!longPressStarted && canMakeLongPress)
                {
                    
                    if (_OnLongPressDownluafunc != null)
					{

						longPressStarted = true;
                        _OnLongPressDownluafunc.Call(gameObject);
					}
                }
            }
        }

		public void OnPointerEnter(PointerEventData eventData)
		{
			OnHover = true;
		}

		public void OnPointerExit(PointerEventData eventData)
		{
			OnHover = false;
		}

		public void OnDrag(PointerEventData eventData)
		{

			if (ScrollRectParent != null)
			{
				//Debug.LogError("ScrollRectParent");
				ScrollRectParent.OnDrag(eventData);
			}

            if (_OnDragingluafunc != null) _OnDragingluafunc.Call(gameObject);
		}
		public void OnEndDrag(PointerEventData eventData)
		{
			if (ScrollRectParent != null)
				ScrollRectParent.OnEndDrag(eventData);

            

            if (_OnDragEndluafunc != null) _OnDragEndluafunc.Call(gameObject);
			//dragStarted = false;

		}
		public void OnBeginDrag(PointerEventData eventData)
		{
			if (GetComponentInParent<ScrollRect>() != null)
				ScrollRectParent = GetComponentInParent<ScrollRect>();

			if (ScrollRectParent != null)
			{
				ScrollRectParent.OnBeginDrag(eventData);
				dragStarted = true;
			}
            

            if (_OnDragStartluafunc != null) _OnDragStartluafunc.Call(gameObject);
			
		}


        public static GameObject PickUIObjAt(Vector3 pos)
        {
            var ed = new PointerEventData(EventSystem.current);
            ed.position = pos;
            var list = new List<RaycastResult>();
            EventSystem.current.RaycastAll(ed, list);
            if (list.Count > 0)
            {
                var hit = list[0];
                return hit.gameObject;
            }
            return null;
        }

	}
}
