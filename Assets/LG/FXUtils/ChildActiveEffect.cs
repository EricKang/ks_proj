using System.Collections;
using UnityEngine;

public class ChildActiveEffect : MonoBehaviour, ISimpleEffect
{
	public float delayInterval = 0.05f;
	public float delayStart = 0f;
	public bool reverse = false;
	
	public void Play()
	{	
		StartCoroutine( ActiveChild() );
	}
	
	private IEnumerator ActiveChild()
	{
		if( delayStart > 0f )
			yield return new WaitForSeconds( delayStart );
		
		int length = transform.childCount;
		if( length == 0 )
			yield break;
		
		int delta = reverse ? -1 : 1;
		int current = reverse ? length-1 : 0;
		int target = reverse ? 0 : length-1;
		
		while( true )
		{
			Transform t = transform.GetChild( current );
			t.gameObject.SetActive( true );
			
			if( current == target )
				break;
			
			yield return new WaitForSeconds( delayInterval );
			
			current += delta; 
		}
	}

	public void Stop()
	{	
		StopAllCoroutines();
		
		foreach( Transform t in transform )
		{
			t.gameObject.SetActive( false );
		}
	}
}

