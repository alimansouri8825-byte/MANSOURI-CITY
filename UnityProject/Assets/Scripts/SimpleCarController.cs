using UnityEngine;

public class SimpleCarController : MonoBehaviour
{
    public static SimpleCarController ActiveCar;
    public float acceleration = 11f;
    public float turnSpeed = 75f;
    public float maxSpeed = 17f;
    Rigidbody body;
    ThirdPersonController driver;
    float speed;
    void Awake()
    {
        body = GetComponent<Rigidbody>();
        body.mass = 1050f;
        body.drag = 1.2f;
        body.angularDrag = 3.5f;
        body.interpolation = RigidbodyInterpolation.Interpolate;
        body.constraints = RigidbodyConstraints.FreezeRotationX | RigidbodyConstraints.FreezeRotationZ;
    }
    public void Enter(ThirdPersonController player)
    {
        if (ActiveCar != null) return;
        driver = player;
        ActiveCar = this;
        player.transform.SetParent(transform);
        player.transform.localPosition = Vector3.up;
        player.transform.localRotation = Quaternion.identity;
    }
    void FixedUpdate()
    {
        if (ActiveCar != this) return;
        float throttle = Input.GetAxis("Vertical");
        float steer = Input.GetAxis("Horizontal");
        speed = Mathf.MoveTowards(speed, throttle * maxSpeed, acceleration * Time.fixedDeltaTime);
        body.MovePosition(body.position + transform.forward * speed * Time.fixedDeltaTime);
        if (Mathf.Abs(speed) > 0.5f)
            body.MoveRotation(body.rotation * Quaternion.Euler(0, steer * turnSpeed * Time.fixedDeltaTime * Mathf.Sign(speed), 0));
        if (Input.GetKey(KeyCode.Space)) speed = Mathf.MoveTowards(speed, 0, 20f * Time.fixedDeltaTime);
    }
    void Update()
    {
        if (ActiveCar == this && Input.GetKeyDown(KeyCode.E))
        {
            ActiveCar = null;
            ThirdPersonController p = driver;
            p.transform.SetParent(null);
            p.ExitCar(transform.position + transform.right * 2f + Vector3.up * 0.2f);
            driver = null;
        }
    }
}
