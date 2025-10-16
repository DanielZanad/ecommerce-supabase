// @ts-ignore - Deno environment
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const SUPABASE_URL = Deno.env.get("URL");
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SERVICE_ROLE_KEY") as string;
const SENDGRID_API_KEY = Deno.env.get("SENDGRID_API_KEY") as string;
const FROM_EMAIL = "hollosilk@proton.me";
const supabase = createClient(
  SUPABASE_URL as string,
  SUPABASE_SERVICE_ROLE_KEY,
);
Deno.serve(async (req) => {
  try {
    const { order_id } = await req.json();
    if (!order_id) {
      return new Response(
        JSON.stringify({
          error: "order_id is required",
        }),
        {
          status: 400,
        },
      );
    }
    // Buscar informações do pedido e cliente
    const { data: order, error: orderError } = await supabase.from(
      "order_summary",
    ).select("order_id, customer_name, auth_uid, total, status").eq(
      "order_id",
      order_id,
    ).single();
    if (orderError || !order) {
      throw new Error(`Order not found: ${orderError?.message || "Unknown"}`);
    }
    // Buscar email do cliente
    const { data: customer, error: customerError } = await supabase.from(
      "customers",
    ).select("email, name").eq("auth_uid", order.auth_uid).single();
    if (customerError || !customer) throw new Error("Customer not found");
    // Montar o conteúdo do e-mail
    const subject = `Confirmação do seu pedido #${order.order_id}`;
    const html = `
      <h2>Olá, ${customer.name}!</h2>
      <p>Recebemos seu pedido com sucesso.</p>
      <p><b>Status:</b> ${order.status}</p>
      <p><b>Total:</b> R$ ${order.total.toFixed(2)}</p>
      <p>Obrigado por comprar conosco 💙</p>
    `;
    // Enviar o e-mail via API REST do SendGrid
    const res = await fetch("https://api.sendgrid.com/v3/mail/send", {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${SENDGRID_API_KEY}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        personalizations: [
          {
            to: [
              {
                email: customer.email,
              },
            ],
          },
        ],
        from: {
          email: FROM_EMAIL,
          name: "Loja Exemplo",
        },
        subject,
        content: [
          {
            type: "text/html",
            value: html,
          },
        ],
      }),
    });
    if (!res.ok) {
      const errText = await res.text();
      throw new Error(`SendGrid error: ${res.status} - ${errText}`);
    }
    return new Response(
      JSON.stringify({
        success: true,
        message: "Email sent successfully",
      }),
      {
        status: 200,
      },
    );
  } catch (err) {
    console.error("Error sending email:", err);
    return new Response(
      JSON.stringify({
        error: err instanceof Error ? err.message : String(err),
      }),
      {
        status: 500,
      },
    );
  }
});
