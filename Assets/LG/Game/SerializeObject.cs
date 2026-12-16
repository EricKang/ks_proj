using LitJson;
//using NUnit.Framework.Constraints;

namespace LG
{
    public abstract class SerializeObject
    {
        [JsonAlias("id")]
		public int Id { get; set; }

		public virtual void Convert()
        {
        }
    }
}
