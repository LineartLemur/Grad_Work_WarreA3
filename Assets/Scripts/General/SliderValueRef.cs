using UnityEngine;
using TMPro;

public class SliderValueRef : MonoBehaviour
{
    [SerializeField] private TMP_Text valueText;

    public void ChangeValue(float value)
    {
        valueText.text = value.ToString("0.0");
    }
}