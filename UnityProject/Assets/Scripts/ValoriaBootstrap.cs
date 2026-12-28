using UnityEngine;

public class ValoriaBootstrap : MonoBehaviour
{
    Material matRoad, matGround, matConcrete, matWall, matGlass, matGreen, matCar;
    void Start()
    {
        Application.targetFrameRate = 30;
        QualitySettings.vSyncCount = 0;
        QualitySettings.shadows = ShadowQuality.HardOnly;
        QualitySettings.shadowResolution = ShadowResolution.Low;
        BuildMaterials();
        BuildWorld();
        BuildPlayer();
        BuildCar();
        BuildLight();
        BuildHUD();
    }
    Material Make(string name, Color color)
    {
        Material m = new Material(Shader.Find("Standard"));
        m.name = name; m.color = color; return m;
    }
    void BuildMaterials()
    {
        matRoad = Make("Asphalt", new Color(.13f,.14f,.15f));
        matGround = Make("Ground", new Color(.24f,.31f,.22f));
        matConcrete = Make("Sidewalk", new Color(.48f,.48f,.45f));
        matWall = Make("Warm city plaster", new Color(.58f,.48f,.36f));
        matGlass = Make("Blue shop glass", new Color(.16f,.32f,.39f));
        matGreen = Make("Park green", new Color(.15f,.34f,.18f));
        matCar = Make("Deep red car", new Color(.55f,.035f,.025f));
    }
    GameObject Cube(string name, Vector3 pos, Vector3 scale, Material mat)
    {
        GameObject g = GameObject.CreatePrimitive(PrimitiveType.Cube);
        g.name=name; g.transform.position=pos; g.transform.localScale=scale;
        if(mat) g.GetComponent<Renderer>().material=mat;
        return g;
    }
    void BuildWorld()
    {
        Cube("VALORIA terrain",new Vector3(0,-.35f,0),new Vector3(180,.5f,180),matGround);
        Cube("Main boulevard",new Vector3(0,-.04f,0),new Vector3(14,.12f,180),matRoad);
        Cube("Cross street",new Vector3(0,.0f,0),new Vector3(180,.12f,12),matRoad);
        for(int i=-4;i<=4;i++)
        {
            float p=i*18f;
            Cube("Westside sidewalk",new Vector3(-9,.02f,p),new Vector3(3,.22f,16),matConcrete);
            Cube("Eastside sidewalk",new Vector3(9,.02f,p),new Vector3(3,.22f,16),matConcrete);
            Cube("North sidewalk",new Vector3(p,.02f,-8),new Vector3(16,.22f,3),matConcrete);
            Cube("South sidewalk",new Vector3(p,.02f,8),new Vector3(16,.22f,3),matConcrete);
            if(i%2==0)
            {
                Building(new Vector3(-22,0,p),new Vector3(13,Random.Range(9,17),13));
                Building(new Vector3(22,0,p+7),new Vector3(13,Random.Range(10,20),13));
                Building(new Vector3(p,0,23),new Vector3(13,Random.Range(8,15),13));
                Building(new Vector3(p,0,-23),new Vector3(13,Random.Range(9,18),13));
            }
        }
        for(int z=-70;z<=70;z+=14)
        {
            Cube("Lane marking",new Vector3(0,.035f,z),new Vector3(.22f,.025f,5),Make("Road paint",Color.white));
            Cube("Street lamp pole",new Vector3(-7,.0f,z),new Vector3(.18f,5,.18f),matConcrete);
            Cube("Street lamp head",new Vector3(-7,2.55f,z),new Vector3(1.2f,.18f,.35f),Make("Lamp",new Color(1f,.83f,.52f)));
        }
        Cube("WESTSIDE sign base",new Vector3(-34,.5f,-42),new Vector3(8,1,1),matCar);
    }
    void Building(Vector3 p,Vector3 s)
    {
        Cube("Westside building",p+Vector3.up*s.y/2f,s,matWall);
        for(float y=2.2f;y<s.y-1f;y+=3f)
            for(float x=-s.x/2f+2;x<s.x/2f-1;x+=3.5f)
                Cube("Window",p+new Vector3(x,y,-s.z/2f-.07f),new Vector3(1.5f,1.35f,.12f),matGlass);
        Cube("Roof trim",p+Vector3.up*(s.y+.15f),new Vector3(s.x+.3f,.3f,s.z+.3f),matConcrete);
    }
    void BuildPlayer()
    {
        GameObject p=GameObject.CreatePrimitive(PrimitiveType.Capsule);
        p.name="KAYZER VEX"; p.transform.position=new Vector3(0,1.2f,-10);
        p.GetComponent<Renderer>().material=Make("Player jacket",new Color(.08f,.1f,.15f));
        p.AddComponent<CharacterController>();
        p.AddComponent<ThirdPersonController>();
        Camera cam=new GameObject("VALORIA Camera").AddComponent<Camera>();
        cam.tag="MainCamera"; cam.gameObject.AddComponent<AudioListener>();
        FollowCamera follow=cam.gameObject.AddComponent<FollowCamera>();
        follow.target=p.transform;
        p.GetComponent<ThirdPersonController>().view=cam.transform;
    }
    void BuildCar()
    {
        GameObject car=new GameObject("VALORIA coupe");
        car.transform.position=new Vector3(4,.9f,-8);
        GameObject body=Cube("Car body",car.transform.position,new Vector3(2, .7f,4),matCar);
        body.transform.SetParent(car.transform,true);
        GameObject cabin=Cube("Car cabin",car.transform.position+Vector3.up*.62f,new Vector3(1.55f,.65f,1.9f),matGlass);
        cabin.transform.SetParent(car.transform,true);
        foreach(float x in new float[]{-1f,1f})
            foreach(float z in new float[]{-1.25f,1.25f})
            {
                GameObject w=GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                w.name="Wheel"; w.transform.SetParent(car.transform);
                w.transform.localPosition=new Vector3(x,-.25f,z);
                w.transform.localRotation=Quaternion.Euler(0,0,90);
                w.transform.localScale=new Vector3(.72f,.22f,.72f);
                w.GetComponent<Renderer>().material=matRoad;
            }
        BoxCollider col=car.AddComponent<BoxCollider>(); col.size=new Vector3(2,1.4f,4);
        car.AddComponent<Rigidbody>();
        car.AddComponent<SimpleCarController>();
    }
    void BuildLight()
    {
        RenderSettings.ambientLight=new Color(.55f,.55f,.55f);
        GameObject sun=new GameObject("Valoria Sun");
        Light l=sun.AddComponent<Light>(); l.type=LightType.Directional;
        l.intensity=1.05f; l.shadows=LightShadows.Hard;
        sun.transform.rotation=Quaternion.Euler(48,-32,0);
    }
    void BuildHUD()
    {
        GameObject canvas=new GameObject("VALORIA HUD");
        Canvas c=canvas.AddComponent<Canvas>(); c.renderMode=RenderMode.ScreenSpaceOverlay;
        canvas.AddComponent<UnityEngine.UI.CanvasScaler>();
        canvas.AddComponent<UnityEngine.UI.GraphicRaycaster>();
        GameObject label=new GameObject("Controls");
        label.transform.SetParent(canvas.transform,false);
        var t=label.AddComponent<UnityEngine.UI.Text>();
        t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");
        t.text="MANSOURI CITY  |  VALORIA\nWASD Move  •  SHIFT Run  •  SPACE Jump/Brake  •  E Enter/Exit Car\nWESTSIDE  -  ALPHA BUILD";
        t.fontSize=18; t.color=Color.white; t.alignment=TextAnchor.UpperLeft;
        RectTransform r=t.rectTransform; r.anchorMin=new Vector2(0,1); r.anchorMax=new Vector2(0,1);
        r.pivot=new Vector2(0,1); r.anchoredPosition=new Vector2(20,-20); r.sizeDelta=new Vector2(650,100);
    }
}
