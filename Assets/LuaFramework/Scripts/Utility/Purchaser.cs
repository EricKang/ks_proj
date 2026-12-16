using LuaInterface;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Purchasing;
using UnityEngine.Purchasing.Security;

public class Purchaser : MonoBehaviour, IStoreListener
{

    private IStoreController mStoreController;
    private IExtensionProvider mExtensionProvider;
    ConfigurationBuilder builder;
    public static string kProductIDConsumable = "consumable";   //消耗商品
    public static string kProductIDNonConsumable = "nonconsumable";   //非消耗商品
    public static string kProductIDSubscription = "subscription";       //订阅产品


    //商品
    private const string product_1 = "com.gg.prduct1";
    private const string product_2 = "buy_gold_002";
    private const string product_3 = "buy_gold_003";
    private const string product_4 = "buy_gold_004";

    LuaFunction onsuccess;
    LuaFunction onfaild;

    private bool ISGoogle = true;
    private static Purchaser _instance = null;
    public static Purchaser Instance() {
        if (_instance == null) {
            GameObject _go = new GameObject();
            _go.name = "Purchaser";
            Purchaser _pc = _go.AddComponent<Purchaser>();

            _instance = _pc;
        }
        return _instance;
    }

    void Awake() {
        DontDestroyOnLoad(this.gameObject);
    }

    void Start()
    {
        /*if (mStoreController == null)
        {
            InitPurchasing();
        }*/
    }


    public void InitCallback(LuaFunction _onsuccess , LuaFunction _onfaild) {
        _onsuccess.AddRef();
        _onfaild.AddRef();
        this.onsuccess = _onsuccess;
        this.onfaild = _onfaild;
    }


    //初始化
    public void InitPurchasing(LuaTable _ltable)
    {
        if (IsInitialized())
        {
            return;
        }
        var dic = _ltable.ToDictTable<string, string>().ToDictionary();

        // Create a builder, first passing in a suite of Unity provided stores.
        var builder = ConfigurationBuilder.Instance(StandardPurchasingModule.Instance());

        foreach (var kv in dic)
        {
            //req.AddHeader(kv.Key, kv.Value);
            builder.AddProduct(kv.Key, ProductType.Consumable, new IDs
            {
                {kv.Key, kv.Value }
            });
        }


        //添加商品ID和类型 对应定义的商品ID
        /*builder.AddProduct(product_1, ProductType.Consumable, new IDs
            {
                {product_1, GooglePlay.Name }
            });
        builder.AddProduct(product_2, ProductType.Consumable, new IDs
            {
                {product_2, GooglePlay.Name }
            });
        builder.AddProduct(product_3, ProductType.Consumable, new IDs
            {
                {product_3, GooglePlay.Name }
            });
        builder.AddProduct(product_4, ProductType.Consumable, new IDs
            {
                {product_4, GooglePlay.Name }
            });
            */
        UnityPurchasing.Initialize(this, builder);
    }


    //购买
    public void BuyProduct(string productID)
    {
        //ISGoogle = false;
        if (IsInitialized() && ISGoogle == true)
        {
            Product produdt = mStoreController.products.WithID(productID);
            if (produdt != null && produdt.availableToPurchase)
            {
                mStoreController.InitiatePurchase(produdt);

                Debug.Log(produdt.metadata.localizedPrice);
            }
            else
            {
                Debug.Log("fail");
            }
        }
        else
        {
            Debug.Log("BuyProductID FAIL. Not initialized.");
        }
    }

    //恢复购买
    public void ReSotre()
    {
        if (!IsInitialized())
        {
            return;
        }

        if (mExtensionProvider != null && (Application.platform == RuntimePlatform.IPhonePlayer || Application.platform == RuntimePlatform.OSXPlayer))
        {
            var apple = mExtensionProvider.GetExtension<IAppleExtensions>();
            apple.RestoreTransactions((result) =>
            {
                // Restore purchases initiated. See ProcessPurchase for any restored transacitons.
                Debug.Log("RestorePurchases continuing: " + result + ". If no further messages, no purchases available to restore.");
            });
        }
    }

    private bool IsInitialized()
    {
        return mStoreController != null && mExtensionProvider != null;
    }



    public void BuyConsumable1()
    {

        BuyProduct(product_1);
    }

    public void BuyConsumable2()
    {

        BuyProduct(product_2);
    }

    public void BuyConsumable3()
    {

        BuyProduct(product_3);
    }

    public void BuyConsumable4()
    {

        BuyProduct(product_4);
    }


    //---------------IStoreListener的四个接口的实现-----------

    //初始化成功
    public void OnInitialized(IStoreController controller, IExtensionProvider extensions)
    {
        mStoreController = controller;
        mExtensionProvider = extensions;
        Debug.Log("----------------初始化成功---------------------");

    }

    //初始化失败
    public void OnInitializeFailed(InitializationFailureReason error, string message) { OnInitializeFailed(error); Debug.Log(message); }
    public void OnInitializeFailed(InitializationFailureReason error)
    {

        Debug.Log("----------------初始化失败-------------------- -：" + error);
    }

    //购买失败
    public void OnPurchaseFailed(Product e, PurchaseFailureReason p)
    {

        /*var wrapper = (Dictionary<string, object>)MiniJson.JsonDecode(e.receipt);
        var store = (string)wrapper["Store"];

        var payload = (string)wrapper["Payload"];
        ISGoogle = true;
        var gpDetails = (Dictionary<string, object>)MiniJson.JsonDecode(payload);
        var gpJson = (string)gpDetails["json"];
        var gpSig = (string)gpDetails["signature"];
        */
        if (onfaild != null)
        {
            onfaild.Call(e,p);
        }
        Debug.Log("购买失败--------------------");
    }


    //购买成功和恢复成功的回调，可以根据id的不同进行不同的操作
    public PurchaseProcessingResult ProcessPurchase(PurchaseEventArgs e)
    {
        /*var wrapper = (Dictionary<string, object>)MiniJson.JsonDecode(e.purchasedProduct.receipt);
        var store = (string)wrapper["Store"];
        ISGoogle = true;
        var payload = (string)wrapper["Payload"];

        var gpDetails = (Dictionary<string, object>)MiniJson.JsonDecode(payload);
        var gpJson = (string)gpDetails["json"];
        var gpSig = (string)gpDetails["signature"];*/
        if (onsuccess != null) {
            onsuccess.Call(e);
        }


        return PurchaseProcessingResult.Complete;

    }


} 